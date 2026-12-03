using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application.Systems;
using FluentValidation;

namespace OpenTrpg.Core.Application.Items;

public sealed class InventoryOperations(
    IItemTemplateRepository templates,
    CampaignSystems systems,
    IChangeRequestRepository changeRequests,
    IValidator<AddInventoryItemRequest> addValidator,
    IValidator<AdjustMoneyRequest> moneyValidator,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    private static readonly JsonSerializerOptions PayloadOptions = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    public static string AddRequestType(AddInventoryItemRequest request, IItemSystem items) =>
        request.TemplateId is null || !(request.Overrides?.ToDomain(items).Normalize().IsEmpty ?? true)
            ? ChangeRequestTypes.CustomItem
            : ChangeRequestTypes.AddItem;

    public async Task<CharacterItem> AddAsync(Character character, AddInventoryItemRequest request, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var (template, overrides) = await ResolveAddAsync(character.CampaignId, request, cancellationToken);
        var stackable = (await systems.ForCampaignAsync(character.CampaignId, cancellationToken)).Items.IsStackable(EffectiveItem.Resolve(template, overrides));
        return character.AddItem(template?.Id, overrides, request.Quantity, stackable, now);
    }

    public async Task EnsureCanAddAsync(Guid campaignId, AddInventoryItemRequest request, CancellationToken cancellationToken) =>
        await ResolveAddAsync(campaignId, request, cancellationToken);

    public async Task<(ItemTemplate? Template, ItemOverrides Overrides)> ResolveAddAsync(Guid campaignId, AddInventoryItemRequest request, CancellationToken cancellationToken)
    {
        var template = request.TemplateId is { } templateId
            ? await templates.GetSelectableAsync(campaignId, templateId, cancellationToken) ?? throw ItemErrors.UnknownTemplate()
            : null;
        var items = (await systems.ForCampaignAsync(campaignId, cancellationToken)).Items;
        var overrides = (request.Overrides?.ToDomain(items) ?? ItemOverrides.None()).Normalize();
        if (template is null && overrides.Name is null)
        {
            throw AppException.Validation("overrides.name", Strings.ItemTemplateNeedsName);
        }

        return (template, overrides);
    }

    public async Task<ChangeRequestDto> RequestAsync<TPayload>(
        Character character,
        Guid requestedByUserId,
        string type,
        TPayload payload,
        CancellationToken cancellationToken,
        object? before = null)
    {
        var request = ChangeRequest.Create(
            character.CampaignId,
            character.Id,
            requestedByUserId,
            type,
            JsonSerializer.Serialize(payload, PayloadOptions),
            clock.UtcNow,
            before is null ? null : JsonSerializer.Serialize(before, PayloadOptions));
        changeRequests.Add(request);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.ChangeRequestUpdatedAsync(character.CampaignId, character.Id, request.Id, clock.UtcNow, cancellationToken);
        var view = (await changeRequests.ListViewsAsync(new ChangeRequestQuery(Id: request.Id), cancellationToken)).Single();
        return ChangeRequestDto.From(view, await systems.ForCampaignAsync(view.Request.CampaignId, cancellationToken));
    }

    public async Task ApplyApprovedAsync(Character character, ChangeRequest request, DateTimeOffset now, CancellationToken cancellationToken)
    {
        switch (request.Type)
        {
            case ChangeRequestTypes.AddItem or ChangeRequestTypes.CustomItem:
                var add = Deserialize<AddInventoryItemRequest>(request.PayloadJson);
                await ValidateAsync(addValidator, add, cancellationToken);
                await AddAsync(character, add, now, cancellationToken);
                break;
            case ChangeRequestTypes.RemoveItem:
                var remove = Deserialize<RemoveItemPayload>(request.PayloadJson);
                if (!character.Items.Any(i => i.Id == remove.ItemId))
                {
                    throw AppException.Conflict(Strings.ItemNoLongerInInventory);
                }

                if ((await systems.ForCharacterAsync(character, cancellationToken)).Items.EntryLockProblem(character.FindItem(remove.ItemId), ItemEntryUses.Remove) is { } locked)
                {
                    throw AppException.Conflict(locked);
                }

                character.RemoveItem(remove.ItemId, remove.Quantity, now);
                break;
            case ChangeRequestTypes.AdjustMoney:
                var money = Deserialize<AdjustMoneyRequest>(request.PayloadJson);
                await ValidateAsync(moneyValidator, money, cancellationToken);
                MoneyLimits.EnsureCharacterCanReceive(character, money.Delta, (await systems.ForCharacterAsync(character, cancellationToken)).Currency);
                character.AdjustMoney(money.Delta, now);
                break;
            default:
                throw new ArgumentOutOfRangeException(nameof(request), request.Type, "Not an inventory change request.");
        }
    }

    private static T Deserialize<T>(string json)
        where T : class
    {
        try
        {
            return JsonSerializer.Deserialize<T>(json, PayloadOptions) ?? throw InvalidPayload();
        }
        catch (JsonException)
        {
            throw InvalidPayload();
        }
    }

    private static async Task ValidateAsync<T>(IValidator<T> validator, T value, CancellationToken cancellationToken)
    {
        var validation = await validator.ValidateAsync(value, cancellationToken);
        if (!validation.IsValid)
        {
            throw AppException.Validation("payload", validation.Errors[0].ErrorMessage);
        }
    }

    private static AppException InvalidPayload() =>
        AppException.Validation("payload", Strings.ItemInvalidInventoryPayload);
}
