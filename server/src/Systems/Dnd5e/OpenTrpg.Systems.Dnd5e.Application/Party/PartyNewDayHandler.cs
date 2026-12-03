using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Party;

public sealed record PartyNewDayRequest(IReadOnlyList<Guid>? CharacterIds);

public sealed class PartyNewDayRequestValidator : AbstractValidator<PartyNewDayRequest>
{
    public PartyNewDayRequestValidator()
    {
        RuleFor(x => x.CharacterIds!)
            .Must(ids => ids.Count <= PartyRestRequestValidator.MaxCharacters)
            .WithMessage(_ => string.Format(Strings.PartyCharacterCount, PartyRestRequestValidator.MaxCharacters))
            .Must(ids => ids.All(id => id != Guid.Empty)).WithMessage(_ => Strings.PartyCharactersInvalid)
            .When(x => x.CharacterIds is not null)
            .OverridePropertyName("characterIds");
    }
}

public sealed class PartyNewDayHandler(
    Dnd5ePartyLoader loader,
    ICharacterSheetService sheets,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<PartyDto> HandleAsync(Guid currentUserId, Guid campaignId, PartyNewDayRequest? request, CancellationToken cancellationToken = default)
    {
        var party = await loader.LoadAsync(campaignId, currentUserId, cancellationToken);
        var targets = Dnd5ePartyLoader.Select(party, request?.CharacterIds);
        var now = clock.UtcNow;
        var recharged = targets.Where(c => c.Recharge(RechargeScopes.NewDay, now).Count > 0).ToList();

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.NotifyAsync(new CampaignEvent(Dnd5eEventTypes.PartyNewDay, campaignId, null, null, now), cancellationToken);
        foreach (var character in recharged)
        {
            await notifier.CharacterUpdatedAsync(campaignId, character.Id, now, cancellationToken);
        }

        return new PartyDto(await sheets.BuildPartyAsync(party, cancellationToken));
    }
}
