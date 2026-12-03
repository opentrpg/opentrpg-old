using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public sealed partial record Dnd5eItem
{
    public static Dnd5eItem None { get; } = new();

    public ItemRarity? Rarity { get; init; }

    public bool RequiresAttunement { get; init; }

    public string? DamageDice { get; init; }

    public string? DamageType { get; init; }

    public string? VersatileDice { get; init; }

    public IReadOnlyList<string> Properties { get; init; } = [];

    public int? RangeNormal { get; init; }

    public int? RangeLong { get; init; }

    public int? ArmorClassBase { get; init; }

    public bool AddDexModifier { get; init; }

    public int? MaxDexBonus { get; init; }

    public int? StrengthMinimum { get; init; }

    public bool StealthDisadvantage { get; init; }

    public IReadOnlyList<string> Effects { get; init; } = [];

    public IReadOnlyList<ItemModifier> Modifiers { get; init; } = [];

    public JsonObject Extra { get; init; } = [];

    public int AttackBonus => SumOf(ItemModifierKind.AttackBonus);

    public int DamageBonus => SumOf(ItemModifierKind.DamageBonus);

    public bool IsActive(bool equipped, bool attuned) => equipped && (!RequiresAttunement || attuned);

    public string Tags()
    {
        var tags = new List<string>();
        if (Rarity is { } rarity)
        {
            tags.Add(Dnd5eItemTags.RarityTag(rarity));
        }

        tags.AddRange(Properties.Select(p => p.Trim().ToLowerInvariant()).Where(p => p.Length > 0).Distinct(StringComparer.Ordinal).Select(p => $"prop:{p}"));
        return tags.Count == 0 ? string.Empty : $"|{string.Join('|', tags)}|";
    }

    private int SumOf(ItemModifierKind kind) => Modifiers.Where(m => m.Kind == kind).Sum(m => m.Value);
}

public static class Dnd5eItemTags
{
    public const string AnyRarity = "|rarity:";

    public static string RarityTag(ItemRarity rarity) => $"rarity:{rarity.ToString().ToLowerInvariant()}";

    public static string Rarity(ItemRarity rarity) => $"|{RarityTag(rarity)}|";

    public static string Property(string property) => $"|prop:{property.Trim().ToLowerInvariant()}|";
}
