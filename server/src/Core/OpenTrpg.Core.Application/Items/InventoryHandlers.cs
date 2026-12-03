using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Application.Items;

public sealed class GetInventoryHandler(CharacterLoader loader, InventoryReader reader)
{
    public async Task<InventoryDto> HandleAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        if (!loaded.Character.CanViewSheet(currentUserId, loaded.IsDm))
        {
            throw AppException.Forbidden(Strings.ItemInventoryViewOwnerOrDmOnly);
        }

        return await reader.BuildAsync(loaded.Character, cancellationToken);
    }
}

public sealed record InventoryChangeResult(CharacterItemDto? Item, InventoryDto? Inventory, ChangeRequestDto? ChangeRequest);

public sealed class AddInventoryItemHandler(
    CharacterLoader loader,
    InventoryOperations operations,
    InventoryReader reader,
    InventoryHooks hooks,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<InventoryChangeResult> HandleAsync(Guid currentUserId, Guid characterId, AddInventoryItemRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        var mode = character.ResolveSheetEdit(currentUserId, loaded.IsDm);

        if (mode == SheetEditMode.Direct)
        {
            var item = await operations.AddAsync(character, request, clock.UtcNow, cancellationToken);
            await hooks.ChangedAsync(character, InventoryChangeKinds.Added, item.Id, cancellationToken);
            await unitOfWork.SaveChangesAsync(cancellationToken);
            await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, clock.UtcNow, cancellationToken);
            return new InventoryChangeResult(await reader.BuildItemAsync(item, cancellationToken), null, null);
        }

        var (template, _) = await operations.ResolveAddAsync(character.CampaignId, request, cancellationToken);
        var items = await reader.ItemsAsync(character.CampaignId, cancellationToken);
        var before = template is null ? null : new { template = ItemDetailDto.From(template, items, ContentTexts.Originals).WithoutNullSystemValues() };
        var payload = request with { Overrides = request.Overrides?.WithoutNullSystemValues() };
        var changeRequest = await operations.RequestAsync(character, currentUserId, InventoryOperations.AddRequestType(request, items), payload, cancellationToken, before);
        return new InventoryChangeResult(null, null, changeRequest);
    }
}

public sealed class UpdateInventoryItemHandler(
    CharacterLoader loader,
    InventoryReader reader,
    InventoryHooks hooks,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<CharacterItemDto> HandleAsync(Guid currentUserId, Guid characterId, Guid itemId, UpdateInventoryItemRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        character.EnsureCanTrack(currentUserId, loaded.IsDm);

        var templates = await reader.TemplatesAsync(character, cancellationToken);
        if (request.System is { } system)
        {
            var items = await reader.ItemsAsync(character.CampaignId, cancellationToken);
            await items.ApplyEntrySystemAsync(new CharacterRef(character), character.FindItem(itemId), system, templates, clock.UtcNow, cancellationToken);
        }

        if (request.Equipped == true && character.FindItem(itemId) is { Equipped: false } toEquip)
        {
            await hooks.EnsureCanEquipAsync(character, toEquip, templates, cancellationToken);
        }

        var item = character.UpdateItem(
            itemId,
            new ItemUpdate
            {
                Equipped = request.Equipped,
                SetNotes = request.Notes.IsSet,
                Notes = request.Notes.Value,
                SortOrder = request.SortOrder,
                SetCharges = request.Charges.IsSet,
                Charges = request.Charges.Value,
            },
            await reader.TraitsAsync(character, templates, itemId, cancellationToken),
            clock.UtcNow);
        if (request.Equipped is not null || request.System is not null)
        {
            await hooks.ChangedAsync(character, InventoryChangeKinds.Updated, item.Id, cancellationToken);
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, clock.UtcNow, cancellationToken);
        return CharacterItemDto.From(item, InventoryView.TemplateOf(templates, item.TemplateId), await reader.ItemsAsync(character.CampaignId, cancellationToken));
    }
}
