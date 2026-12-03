using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Items;

public sealed record CharacterItemDto(
    Guid Id,
    Guid? TemplateId,
    string? TemplateName,
    int Quantity,
    bool Equipped,
    bool Attuned,
    int? Charges,
    int? ChargesMax,
    string? Notes,
    int SortOrder,
    ItemOverridesDto Overrides,
    EffectiveItemDto Effective,
    bool IsCustom,
    string? TemplateIndex = null)
{
    public static CharacterItemDto From(CharacterItem item, ItemTemplate? template)
    {
        var effective = EffectiveItem.Resolve(template, item.Overrides);
        return new CharacterItemDto(
            item.Id,
            item.TemplateId,
            template?.Name,
            item.Quantity,
            item.Equipped,
            item.Attuned,
            item.Charges,
            item.ChargesMax,
            item.Notes,
            item.SortOrder,
            ItemOverridesDto.From(item.Overrides),
            EffectiveItemDto.From(effective),
            effective.IsCustom,
            template?.Index);
    }
}

public sealed record InventoryDto(
    IReadOnlyList<CharacterItemDto> Items,
    int CopperPieces,
    decimal TotalWeightLb,
    int CarryCapacityLb,
    int AttunedCount);
