using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Application.Requirements;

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
    public JsonObject System { get; init; } = [];

    public ElementUsesDto? Uses { get; init; }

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
            System = items.DescribeEntry(item, effective),
            Uses = items.EntryUses(item),
        };
    }
}

public sealed record InventoryDto(
    IReadOnlyList<CharacterItemDto> Items,
    int Money,
    decimal TotalWeight,
    JsonObject System);
