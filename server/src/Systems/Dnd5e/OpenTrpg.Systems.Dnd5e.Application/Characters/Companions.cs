using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class SetCompanionHandler(
    Dnd5eCharacterLoader loader,
    CompanionPlanner planner,
    ICharacterCompanionRepository companions,
    ICharacterSheetService sheets,
    IChangeRequestRepository changeRequests,
    CampaignSystems systems,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<CompanionResult> HandleAsync(
        Guid currentUserId,
        Guid characterId,
        SetCompanionRequest request,
        CancellationToken cancellationToken = default,
        Guid? companionId = null,
        bool add = false)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        character.EnsureCanTrack(currentUserId, loaded.IsDm);
        var grant = await planner.GrantAsync(character, cancellationToken) ?? throw CompanionPlanner.NoCompanionFeature();
        var beast = await planner.RequireBeastAsync(grant.Rule, request.BeastIndex, cancellationToken);
        var (ability, archetype) = CompanionPlanner.RequireChoices(grant.Rule, request.Ability, request.Archetype);
        var name = CharacterCompanion.NormalizeName(request.Name);
        var all = await companions.ListByCharacterAsync(character.Id, cancellationToken);
        var existing = add ? null
            : companionId is { } id ? all.FirstOrDefault(c => c.Id == id) ?? throw CompanionPlanner.NoCompanion()
            : all.FirstOrDefault();
        var now = clock.UtcNow;
        var selection = new CompanionSelection(beast.Index, name, ability, archetype, request.HitDiceRolled);

        var direct = existing is null
            || (string.Equals(existing.BeastIndex, beast.Index, StringComparison.Ordinal) && existing.Ability == ability && existing.Archetype == archetype)
            || character.ResolveSheetEdit(currentUserId, loaded.IsDm) == SheetEditMode.Direct;
        if (direct)
        {
            await planner.ApplyAsync(character, selection, now, cancellationToken, existing?.Id, add || existing is null);
            await unitOfWork.SaveChangesAsync(cancellationToken);
            await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, now, cancellationToken);
            return new CompanionResult(await sheets.BuildDetailAsync(character, cancellationToken), null);
        }

        var beforeName = (await planner.BeastAsync(existing!.BeastIndex, cancellationToken))?.Name ?? existing.BeastIndex;
        var before = new CompanionPayload(existing.BeastIndex, beforeName, existing.Name, null, existing.Ability, existing.Archetype, existing.HitDiceRolled);
        var changeRequest = ChangeRequest.Create(
            character.CampaignId,
            character.Id,
            currentUserId,
            Dnd5eChangeRequestTypes.Companion,
            new CompanionPayload(beast.Index, beast.Name, name, existing.Id, ability, archetype, request.HitDiceRolled).ToJson(),
            now,
            before.ToJson());
        changeRequests.Add(changeRequest);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.ChangeRequestUpdatedAsync(character.CampaignId, character.Id, changeRequest.Id, now, cancellationToken);

        var view = (await changeRequests.ListViewsAsync(new ChangeRequestQuery(Id: changeRequest.Id), cancellationToken)).Single();
        return new CompanionResult(null, ChangeRequestDto.From(view, await systems.ForCampaignAsync(view.Request.CampaignId, cancellationToken)));
    }
}
