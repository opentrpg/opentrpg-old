using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Items;

public static class Dnd5eItemCatalog
{
    public const string Rarity = "rarity";

    public const string Magic = "magic";

    public const string MagicValue = "true";

    public static ItemCatalogInfo Describe() => new(
        Enum.GetValues<ItemCategory>().Select(c => new ItemCatalogOption(c.Key(), Label(c))).ToList(),
        [
            new ItemCatalogFilter(Rarity, Strings.ItemFilterLabelRarity, Enum.GetValues<ItemRarity>().Select(r => new ItemCatalogOption(r.ToString(), Label(r))).ToList()),
            new ItemCatalogFilter(Magic, Strings.ItemFilterLabelMagic, [new ItemCatalogOption(MagicValue, Strings.ItemFilterMagicItems)]),
        ]);

    public static string? FilterTag(string filter, string value) => filter switch
    {
        Rarity => CatalogQueryDefaults.TryParseEnum<ItemRarity>(value, out var rarity) ? Dnd5eItemTags.Rarity(rarity) : null,
        Magic => Dnd5eItemTags.AnyRarity,
        _ => null,
    };

    public static string Label(ItemCategory category) => category switch
    {
        ItemCategory.Weapon => Strings.ItemCategoryLabelWeapon,
        ItemCategory.Armor => Strings.ItemCategoryLabelArmor,
        ItemCategory.Shield => Strings.ItemCategoryLabelShield,
        ItemCategory.AdventuringGear => Strings.ItemCategoryLabelAdventuringGear,
        ItemCategory.Tool => Strings.ItemCategoryLabelTool,
        ItemCategory.Mount => Strings.ItemCategoryLabelMount,
        ItemCategory.Consumable => Strings.ItemCategoryLabelConsumable,
        ItemCategory.MagicItem => Strings.ItemCategoryLabelMagicItem,
        _ => Strings.ItemCategoryLabelOther,
    };

    public static string Label(ItemRarity rarity) => rarity switch
    {
        ItemRarity.Common => Strings.ItemRarityLabelCommon,
        ItemRarity.Uncommon => Strings.ItemRarityLabelUncommon,
        ItemRarity.Rare => Strings.ItemRarityLabelRare,
        ItemRarity.VeryRare => Strings.ItemRarityLabelVeryRare,
        ItemRarity.Legendary => Strings.ItemRarityLabelLegendary,
        ItemRarity.Artifact => Strings.ItemRarityLabelArtifact,
        _ => Strings.ItemRarityLabelVaries,
    };
}
