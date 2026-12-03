using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Items;

internal static class TestItems
{
    public static readonly ItemTemplate ChainMail = ItemTemplate.CreateCatalog(Dnd5eCatalogSources.Srd, "chain-mail", new Dnd5eItemData
    {
        Name = "Chain Mail",
        Category = ItemCategory.Armor,
        Subcategory = "Heavy Armor",
        Cost = 7500,
        WeightLb = 55,
        ArmorClassBase = 16,
        AddDexModifier = false,
        StrengthMinimum = 13,
        StealthDisadvantage = true,
    }.ToTemplateData(), Now);

    public static readonly ItemTemplate Leather = ItemTemplate.CreateCatalog(Dnd5eCatalogSources.Srd, "leather-armor", new Dnd5eItemData
    {
        Name = "Leather Armor",
        Category = ItemCategory.Armor,
        Subcategory = "Light Armor",
        Cost = 1000,
        WeightLb = 10,
        ArmorClassBase = 11,
        AddDexModifier = true,
    }.ToTemplateData(), Now);

    public static readonly ItemTemplate Shield = ItemTemplate.CreateCatalog(Dnd5eCatalogSources.Srd, "shield", new Dnd5eItemData
    {
        Name = "Shield",
        Category = ItemCategory.Shield,
        Subcategory = "Shield",
        Cost = 1000,
        WeightLb = 6,
        ArmorClassBase = 2,
    }.ToTemplateData(), Now);

    public static readonly ItemTemplate Longsword = ItemTemplate.CreateCatalog(Dnd5eCatalogSources.Srd, "longsword", new Dnd5eItemData
    {
        Name = "Longsword",
        Category = ItemCategory.Weapon,
        Subcategory = "Martial Melee",
        Cost = 1500,
        WeightLb = 3,
        DamageDice = "1d8",
        DamageType = "Slashing",
        VersatileDice = "1d10",
        Properties = ["versatile"],
        Description = ["A sword."],
    }.ToTemplateData(), Now);

    public static readonly ItemTemplate Arrow = ItemTemplate.CreateCatalog(Dnd5eCatalogSources.Srd, "arrow", new Dnd5eItemData
    {
        Name = "Arrow",
        Category = ItemCategory.AdventuringGear,
        Subcategory = "Ammunition",
        Cost = 5,
        WeightLb = 0.05m,
    }.ToTemplateData(), Now);

    public static readonly ItemTemplate Rope = ItemTemplate.CreateCatalog(Dnd5eCatalogSources.Srd, "rope", new Dnd5eItemData
    {
        Name = "Rope",
        Category = ItemCategory.AdventuringGear,
        Subcategory = "Standard Gear",
        Cost = 100,
        WeightLb = 10,
    }.ToTemplateData(), Now);

    public static readonly ItemTemplate Healing = ItemTemplate.CreateCatalog(Dnd5eCatalogSources.Srd, "potion-of-healing", new Dnd5eItemData
    {
        Name = "Potion of Healing",
        Category = ItemCategory.MagicItem,
        Subcategory = "Potion",
        Rarity = ItemRarity.Common,
    }.ToTemplateData(), Now);

    public static ItemTemplate Attuned(string name) => ItemTemplate.CreateCatalog(Dnd5eCatalogSources.Srd, name.ToLowerInvariant(), new Dnd5eItemData
    {
        Name = name,
        Category = ItemCategory.MagicItem,
        Subcategory = "Ring",
        Rarity = ItemRarity.Rare,
        RequiresAttunement = true,
    }.ToTemplateData(), Now);

    public static EffectiveItem Effective(ItemTemplate? template, ItemOverrides? overrides = null) =>
        EffectiveItem.Resolve(template, overrides ?? ItemOverrides.None());

    public static ItemOverrides Overrides(Dnd5eItemOverrides system, string? name = null, ItemCategory? category = null, decimal? weight = null) =>
        new() { Name = name, Category = category?.Key(), Weight = weight, SystemJson = system.Normalize().ToJsonString() };

    public static ItemTraits Traits(EffectiveItem item, Func<CharacterItem, EffectiveItem> resolve) =>
        new(item.IsEquippable ? null : "not equippable", i => resolve(i).EquipSlot);
}
