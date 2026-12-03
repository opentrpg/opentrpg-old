using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Application.Items;

public static class ItemSources
{
    public const string Homebrew = CatalogSources.Homebrew;

    public static string Of(ItemTemplate item) => item.IsSrd ? item.Source : Homebrew;
}

public sealed record ItemSummaryDto(
    Guid Id,
    string? Index,
    string Name,
    string Category,
    string Subcategory,
    string? Rarity,
    bool RequiresAttunement,
    int? CostCp,
    decimal? WeightLb,
    string Source)
{
    public IReadOnlyDictionary<string, string>? LocalizedNames { get; init; }

    public static ItemSummaryDto From(ItemTemplate i) => new(
        i.Id, i.Index, i.Name, i.Category.ToString(), i.Subcategory, i.Rarity?.ToString(), i.RequiresAttunement, i.Cost, i.WeightLb, ItemSources.Of(i))
    {
        LocalizedNames = CatalogLocalizedNames.Parse(i.LocalizedNamesJson),
    };
}

public sealed record ItemDetailDto(
    Guid Id,
    Guid? CampaignId,
    string? Index,
    string Name,
    string Category,
    string Subcategory,
    string? Rarity,
    bool RequiresAttunement,
    int? CostCp,
    decimal? WeightLb,
    string? DamageDice,
    string? DamageType,
    string? VersatileDice,
    IReadOnlyList<string> Properties,
    int? RangeNormal,
    int? RangeLong,
    int? ArmorClassBase,
    bool? AddDexModifier,
    int? MaxDexBonus,
    int? StrengthMinimum,
    bool StealthDisadvantage,
    IReadOnlyList<string> Description,
    bool IsSrd,
    DateTimeOffset CreatedAt,
    IReadOnlyList<string> Effects,
    string Source,
    IReadOnlyList<ItemModifierDto> Modifiers)
{
    public System.Text.Json.JsonElement? SystemData { get; init; }

    public IReadOnlyDictionary<string, string>? LocalizedNames { get; init; }

    public static ItemDetailDto From(ItemTemplate i) => new(
        i.Id, i.CampaignId, i.Index, i.Name, i.Category.ToString(), i.Subcategory, i.Rarity?.ToString(), i.RequiresAttunement,
        i.Cost, i.WeightLb, i.DamageDice, i.DamageType, i.VersatileDice, i.Properties, i.RangeNormal, i.RangeLong,
        i.ArmorClassBase, i.AddDexModifier, i.MaxDexBonus, i.StrengthMinimum, i.StealthDisadvantage, i.Description, i.IsSrd, i.CreatedAt,
        i.Effects, ItemSources.Of(i), ItemModifierDto.FromAll(i.Modifiers))
    {
        SystemData = i.SystemDataJson is { } json ? System.Text.Json.JsonDocument.Parse(json).RootElement.Clone() : null,
        LocalizedNames = CatalogLocalizedNames.Parse(i.LocalizedNamesJson),
    };
}
