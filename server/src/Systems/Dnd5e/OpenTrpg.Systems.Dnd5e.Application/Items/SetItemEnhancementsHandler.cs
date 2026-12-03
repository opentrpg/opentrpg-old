using FluentValidation;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Items;

public sealed class SetItemEnhancementsHandler(
    Dnd5eCharacterLoader loader,
    ItemEnhancementPlanner planner,
    ICharacterSheetService sheets,
    IChangeRequestRepository changeRequests,
    CampaignSystems systems,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<ItemEnhancementResult> HandleAsync(
        Guid currentUserId,
        Guid characterId,
        Guid itemId,
        SetItemEnhancementsRequest request,
        CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        character.EnsureCanTrack(currentUserId, loaded.IsDm);
        var item = character.Items.FirstOrDefault(i => i.Id == itemId)
            ?? throw AppException.NotFound(Strings.ItemNotInInventory);
        var grant = await planner.GrantAsync(character, cancellationToken);
        var byFeature = grant is not null && !loaded.IsDm;
        var (options, name) = await planner.ValidateAsync(character, item, request.Options ?? [], byFeature ? grant : null, cancellationToken);
        var now = clock.UtcNow;

        if (byFeature || character.ResolveSheetEdit(currentUserId, loaded.IsDm) == SheetEditMode.Direct)
        {
            character.SetItemEnhancements(item.Id, options, now);
            await sheets.RecalculateAsync(character, cancellationToken);
            await unitOfWork.SaveChangesAsync(cancellationToken);
            await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, now, cancellationToken);
            return new ItemEnhancementResult(await sheets.BuildDetailAsync(character, cancellationToken), null);
        }

        var changeRequest = ChangeRequest.Create(
            character.CampaignId,
            character.Id,
            currentUserId,
            Dnd5eChangeRequestTypes.ItemEnhancement,
            new ItemEnhancementPayload(item.Id, name, options).ToJson(),
            now,
            new ItemEnhancementPayload(item.Id, name, character.ItemEnhancementsOf(item.Id)).ToJson());
        changeRequests.Add(changeRequest);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.ChangeRequestUpdatedAsync(character.CampaignId, character.Id, changeRequest.Id, now, cancellationToken);

        var view = (await changeRequests.ListViewsAsync(new ChangeRequestQuery(Id: changeRequest.Id), cancellationToken)).Single();
        return new ItemEnhancementResult(null, ChangeRequestDto.From(view, await systems.ForCampaignAsync(view.Request.CampaignId, cancellationToken)));
    }

    public async Task ApplyApprovedAsync(Dnd5eCharacter character, string payloadJson, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var payload = ItemEnhancementPayload.Parse(payloadJson)
            ?? throw AppException.Validation("payload", Strings.ItemEnhancementPayloadInvalid);
        var item = character.Items.FirstOrDefault(i => i.Id == payload.ItemId)
            ?? throw AppException.Conflict(Strings.ItemNoLongerInInventory);
        var (options, _) = await planner.ValidateAsync(character, item, payload.Options, null, cancellationToken);
        character.SetItemEnhancements(item.Id, options, now);
        await sheets.RecalculateAsync(character, cancellationToken);
    }
}
