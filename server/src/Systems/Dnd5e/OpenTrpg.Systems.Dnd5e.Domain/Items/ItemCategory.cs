namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public enum ItemCategory
{
    Weapon,
    Armor,
    Shield,
    AdventuringGear,
    Tool,
    Mount,
    Consumable,
    MagicItem,
    Other,
}

public static class ItemCategories
{
    private static readonly Dictionary<string, ItemCategory> ByKey =
        Enum.GetValues<ItemCategory>().ToDictionary(c => c.ToString(), StringComparer.Ordinal);

    public static ItemCategory? Find(string? key) => key is not null && ByKey.TryGetValue(key, out var category) ? category : null;

    public static string Key(this ItemCategory category) => category.ToString();
}
