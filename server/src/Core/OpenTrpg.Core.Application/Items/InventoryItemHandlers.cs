using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Application.Items;

public sealed class UseInventoryItemHandler(CharacterLoader loader, InventoryReader reader, IUnitOfWork unitOfWork, ICampaignNotifier notifier, IDateTimeProvider clock)
{
    public async Task<InventoryDto> HandleAsync(Guid currentUserId, Guid characterId, Guid itemId, AmountRequest? request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        character.EnsureCanTrack(currentUserId, loaded.IsDm);

        var templates = await reader.TemplatesAsync(character, cancellationToken);
        var item = character.FindItem(itemId);
        var consumable = (await reader.ItemsAsync(character.CampaignId, cancellationToken)).IsConsumable(InventoryView.Resolve(templates, item));
        character.UseItem(itemId, request?.Amount ?? 1, consumable, clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, clock.UtcNow, cancellationToken);
        return await reader.BuildAsync(character, cancellationToken);
    }
}

public sealed class RemoveInventoryItemHandler(
    CharacterLoader loader,
    InventoryOperations operations,
    InventoryReader reader,
    InventoryHooks hooks,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<ChangeRequestDto?> HandleAsync(Guid currentUserId, Guid characterId, Guid itemId, RemoveInventoryItemRequest? request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        var mode = character.ResolveSheetEdit(currentUserId, loaded.IsDm);
        var item = character.FindItem(itemId);
        await hooks.EnsureUnlockedAsync(character, item, ItemEntryUses.Remove, "itemId", cancellationToken);
        var quantity = request?.Quantity;
        if (quantity > item.Quantity)
        {
            throw AppException.Validation("quantity", string.Format(Strings.ItemOnlyUnits, item.Quantity));
        }

        if (mode == SheetEditMode.Direct)
        {
            var wasEquipped = item.Equipped;
            character.RemoveItem(itemId, quantity, clock.UtcNow);
            if (wasEquipped)
            {
                await hooks.ChangedAsync(character, InventoryChangeKinds.Removed, itemId, cancellationToken);
            }

            await unitOfWork.SaveChangesAsync(cancellationToken);
            await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, clock.UtcNow, cancellationToken);
            return null;
        }

        var templates = await reader.TemplatesAsync(character, cancellationToken);
        var payload = new RemoveItemPayload(itemId, quantity, InventoryView.Resolve(templates, item).Name);
        return await operations.RequestAsync(character, currentUserId, ChangeRequestTypes.RemoveItem, payload, cancellationToken, new { quantity = item.Quantity });
    }
}

public sealed class AdjustMoneyHandler(
    CharacterLoader loader,
    InventoryOperations operations,
    InventoryReader reader,
    CampaignSystems systems,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<InventoryChangeResult> HandleAsync(Guid currentUserId, Guid characterId, AdjustMoneyRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        var mode = character.ResolveSheetEdit(currentUserId, loaded.IsDm);

        if (mode == SheetEditMode.Direct)
        {
            MoneyLimits.EnsureCharacterCanReceive(character, request.Delta, (await systems.ForCharacterAsync(character, cancellationToken)).Currency);
            character.AdjustMoney(request.Delta, clock.UtcNow);
            await unitOfWork.SaveChangesAsync(cancellationToken);
            await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, clock.UtcNow, cancellationToken);
            return new InventoryChangeResult(null, await reader.BuildAsync(character, cancellationToken), null);
        }

        if (character.Money + (long)request.Delta is < 0 or > Character.MaxMoney)
        {
            throw AppException.Validation("delta", Strings.ItemMoneyResultOutOfRange);
        }

        var trimmed = request with { Reason = string.IsNullOrWhiteSpace(request.Reason) ? null : request.Reason.Trim() };
        var changeRequest = await operations.RequestAsync(character, currentUserId, ChangeRequestTypes.AdjustMoney, trimmed, cancellationToken, new { money = character.Money });
        return new InventoryChangeResult(null, null, changeRequest);
    }
}
