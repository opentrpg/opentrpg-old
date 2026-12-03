using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Party;

public sealed class Dnd5ePartyLoader(PartyLoader party, IDnd5eCharacterRepository characters, CatalogScopeContext scope)
{
    public async Task<IReadOnlyList<Dnd5eCharacter>> LoadAsync(Guid campaignId, Guid actorUserId, CancellationToken cancellationToken)
    {
        await party.RequireDmAsync(campaignId, actorUserId, cancellationToken);
        await scope.UseCampaignAsync(campaignId, cancellationToken);
        return await characters.ListActiveWithDetailsAsync(campaignId, cancellationToken);
    }

    public static IReadOnlyList<Dnd5eCharacter> Select(IReadOnlyList<Dnd5eCharacter> party, IReadOnlyCollection<Guid>? ids) =>
        PartyLoader.Select(party, ids, c => c.Id, c => c.OwnerUserId is not null);
}

public sealed class GetPartyHandler(Dnd5ePartyLoader loader, ICharacterSheetService sheets)
{
    public async Task<PartyDto> HandleAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        var party = await loader.LoadAsync(campaignId, currentUserId, cancellationToken);
        return new PartyDto(await sheets.BuildPartyAsync(party, cancellationToken));
    }
}

public sealed class PartyRestHandler(
    Dnd5ePartyLoader loader,
    ICharacterSheetService sheets,
    CompanionPlanner companions,
    Characters.Entities.EntityRests entityRests,
    RestRequestLoader restRequests,
    IDiceRoller dice,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<PartyDto> HandleAsync(Guid currentUserId, Guid campaignId, PartyRestRequest request, CancellationToken cancellationToken = default)
    {
        var party = await loader.LoadAsync(campaignId, currentUserId, cancellationToken);
        var targets = Dnd5ePartyLoader.Select(party, request.CharacterIds);
        var now = clock.UtcNow;
        await RestAsync(targets, request.Kind, now, cancellationToken);

        var cancelled = await restRequests.CancelPendingAsync(targets.Select(c => c.Id).ToList(), currentUserId, now, cancellationToken);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.NotifyAsync(new CampaignEvent(Dnd5eEventTypes.PartyRest, campaignId, null, null, now), cancellationToken);
        await RestRequestLoader.NotifyAsync(notifier, cancelled, now, cancellationToken);

        foreach (var character in targets.Where(c => c.SpellPreparationPending && request.Kind == PartyRestKinds.Long))
        {
            await notifier.CharacterUpdatedAsync(campaignId, character.Id, now, cancellationToken);
        }

        return new PartyDto(await sheets.BuildPartyAsync(party, cancellationToken));
    }

    public async Task RestAsync(IReadOnlyList<Dnd5eCharacter> targets, string kind, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var sheetsById = await sheets.CalculateManyAsync(targets, cancellationToken);
        var noHitDice = new Dictionary<string, int>(StringComparer.Ordinal);

        foreach (var character in targets)
        {
            var sheet = sheetsById[character.Id];
            if (kind == PartyRestKinds.Long)
            {
                character.LongRest(sheet, now, dice);
            }
            else
            {
                character.ShortRest(noHitDice, sheet, dice, now);
            }
        }

        if (kind == PartyRestKinds.Long)
        {
            await companions.RestoreAfterLongRestAsync(targets, now, cancellationToken);
        }

        await entityRests.AfterRestAsync(targets, kind == PartyRestKinds.Long, now, cancellationToken);
    }
}

public sealed class PartyLevelHandler(
    Dnd5ePartyLoader loader,
    ICharacterSheetService sheets,
    LevelGrants.LevelGrantLog levelGrants,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<PartyDto> GrantAsync(Guid currentUserId, Guid campaignId, PartyLevelRequest? request, CancellationToken cancellationToken = default)
    {
        var party = await loader.LoadAsync(campaignId, currentUserId, cancellationToken);
        var targets = Dnd5ePartyLoader.Select(party, request?.CharacterIds);
        var now = clock.UtcNow;
        var granted = targets.Where(c => c.GrantLevelUp(currentUserId, now)).ToList();
        await levelGrants.RecordAsync(granted, currentUserId, now, cancellationToken);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        foreach (var character in granted)
        {
            var e = new CampaignEvent(Dnd5eEventTypes.LevelUpGranted, campaignId, character.Id, null, now);
            var owners = character.OwnerUserId is { } ownerId ? new[] { ownerId } : [];
            await notifier.PublishAsync(e, CampaignAudience.CampaignAnd(owners), cancellationToken);
        }

        return new PartyDto(await sheets.BuildPartyAsync(party, cancellationToken));
    }

    public async Task<PartyDto> RevokeAsync(Guid currentUserId, Guid campaignId, PartyLevelRequest? request, CancellationToken cancellationToken = default)
    {
        var party = await loader.LoadAsync(campaignId, currentUserId, cancellationToken);
        var targets = Dnd5ePartyLoader.Select(party, request?.CharacterIds);
        var now = clock.UtcNow;
        var revoked = targets.Where(c => c.RevokeLevelUp(now)).ToList();
        await levelGrants.RemoveOpenAsync(revoked, cancellationToken);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        foreach (var character in revoked)
        {
            await notifier.CharacterUpdatedAsync(campaignId, character.Id, now, cancellationToken);
        }

        return new PartyDto(await sheets.BuildPartyAsync(party, cancellationToken));
    }
}
