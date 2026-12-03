using System.Text.Json;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class RetrainingHandler(
    Dnd5eCharacterLoader loader,
    RetrainingPlanner planner,
    ICharacterSheetService sheets,
    IChangeRequestRepository changeRequests,
    CampaignSystems systems,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<RetrainingDto> GetAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        loaded.Character.ResolveSheetEdit(currentUserId, loaded.IsDm);
        return await planner.PlanAsync(loaded.Character, cancellationToken);
    }

    public async Task<RetrainResult> RetrainAsync(Guid currentUserId, Guid characterId, RetrainRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        var mode = character.ResolveSheetEdit(currentUserId, loaded.IsDm);
        var now = clock.UtcNow;
        if (mode == SheetEditMode.Direct)
        {
            await planner.ApplyAsync(character, request, now, cancellationToken);
            await unitOfWork.SaveChangesAsync(cancellationToken);
            await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, now, cancellationToken);
            return new RetrainResult(await sheets.BuildDetailAsync(character, cancellationToken), null);
        }

        var (choice, _, summary) = await planner.ValidateAsync(character, request, cancellationToken);
        var label = await planner.LabelAsync(character, choice, cancellationToken);
        var changeRequest = ChangeRequest.Create(
            character.CampaignId,
            character.Id,
            currentUserId,
            Dnd5eChangeRequestTypes.RetrainChoice,
            new RetrainPayload(choice.Id, request.Asi, request.Feat, request.Ability, label, summary).ToJson(),
            now,
            new RetrainPayload(choice.Id, null, null, null, label, RetrainingPlanner.Describe(choice.Selection)).ToJson());
        changeRequests.Add(changeRequest);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.ChangeRequestUpdatedAsync(character.CampaignId, character.Id, changeRequest.Id, now, cancellationToken);
        var view = (await changeRequests.ListViewsAsync(new ChangeRequestQuery(Id: changeRequest.Id), cancellationToken)).Single();
        return new RetrainResult(null, ChangeRequestDto.From(view, await systems.ForCampaignAsync(view.Request.CampaignId, cancellationToken)));
    }

    public Task ApplyApprovedAsync(Dnd5eCharacter character, string payloadJson, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var payload = RetrainPayload.Parse(payloadJson);
        return planner.ApplyAsync(character, new RetrainRequest(payload.ChoiceId, payload.Asi, payload.Feat, payload.Ability), now, cancellationToken);
    }
}
