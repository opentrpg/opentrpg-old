using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Application.Items;

public sealed record CharacterItemDto(
    Guid Id,
    Guid? TemplateId,
    string? TemplateName,
    int Quantity,
    bool Equipped,
    int? Charges,
    int? ChargesMax,
    string? Notes,
    int SortOrder,
    ItemOverridesDto Overrides,
    EffectiveItemDto Effective,
    bool IsCustom,
    string? TemplateIndex = null)
{
    public CharacterItemSystemDto System { get; init; } = new(false);

    public static CharacterItemDto From(CharacterItem item, ItemTemplate? template, IItemSystem items)
    {
        var effective = EffectiveItem.Resolve(template, item.Overrides);
        return new CharacterItemDto(
            item.Id,
            item.TemplateId,
            template?.Name,
            item.Quantity,
            item.Equipped,
            item.Charges,
            item.ChargesMax,
            item.Notes,
            item.SortOrder,
            ItemOverridesDto.From(item.Overrides, items),
            EffectiveItemDto.From(effective, items),
            effective.IsCustom,
            template?.Index)
        {
            System = new CharacterItemSystemDto(item.Attuned),
        };
    }
}

public sealed record CharacterItemSystemDto(bool Attuned);

public sealed record InventorySystemDto(int CarryCapacity, int AttunedCount);

public sealed record InventoryDto(
    IReadOnlyList<CharacterItemDto> Items,
    int Money,
    decimal TotalWeight,
    InventorySystemDto System);
