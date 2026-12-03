using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Application.Encounters;

public sealed record OwnCombatantDto(Guid Id, Guid CharacterId, string Name, int? Initiative, int InitiativeBonus, bool IsActive);

public sealed record OwnEncounterDto(int Round, bool TurnsStarted, IReadOnlyList<OwnCombatantDto> Combatants);

public sealed record SetInitiativeRequest(int Initiative);

public sealed class SetInitiativeRequestValidator : AbstractValidator<SetInitiativeRequest>
{
    public SetInitiativeRequestValidator() =>
        RuleFor(x => x.Initiative)
            .InclusiveBetween(EncounterCombatant.MinInitiative, EncounterCombatant.MaxInitiative)
            .WithMessage(_ => EncounterRules.InitiativeMessage);
}

public sealed class EncounterInitiativeHandler(
    ICampaignAccess access,
    IEncounterRepository encounters,
    ICharacterRepository characters,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<OwnEncounterDto> GetAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var owned = await OwnedAsync(campaignId, currentUserId, cancellationToken);
        return ToDto(await encounters.GetAsync(campaignId, cancellationToken), owned);
    }

    public async Task<OwnEncounterDto> SetAsync(Guid currentUserId, Guid campaignId, Guid combatantId, SetInitiativeRequest request, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var encounter = await encounters.GetAsync(campaignId, cancellationToken) ?? throw DomainException.NotFound(Strings.EncounterNone);
        var combatant = encounter.Get(combatantId);
        var owned = await OwnedAsync(campaignId, currentUserId, cancellationToken);
        if (!role.IsAtLeast(CampaignRole.DM) && (combatant.CharacterId is not { } characterId || !owned.Contains(characterId)))
        {
            throw DomainException.Forbidden(Strings.EncounterInitiativeNotYours);
        }

        var now = clock.UtcNow;
        combatant.SetInitiative(request.Initiative);
        encounter.Touch(now);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.NotifyAsync(new CampaignEvent(Dnd5eEventTypes.EncounterUpdated, campaignId, null, null, now), cancellationToken);
        return ToDto(encounter, owned);
    }

    private async Task<HashSet<Guid>> OwnedAsync(Guid campaignId, Guid userId, CancellationToken cancellationToken) =>
        (await characters.ListActiveAsync(campaignId, cancellationToken)).Where(c => c.OwnerUserId == userId).Select(c => c.Id).ToHashSet();

    private static OwnEncounterDto ToDto(Dnd5eEncounter? encounter, HashSet<Guid> owned) => encounter is not { IsUnderway: true }
        ? new OwnEncounterDto(1, false, [])
        : new OwnEncounterDto(
            encounter.Round,
            encounter.ActiveCombatantId is not null,
            [.. encounter.InTurnOrder()
                .Where(c => c.CharacterId is { } id && owned.Contains(id))
                .Select(c => new OwnCombatantDto(c.Id, c.CharacterId!.Value, c.Name, c.Initiative, c.InitiativeBonus, c.Id == encounter.ActiveCombatantId))]);
}
