using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Items;

public sealed record EffectiveItem
{
    public static string UnnamedItem => Strings.UnnamedItem;

    private static readonly string[] ConsumableSubcategories = ["Potion", "Scroll", "Ammunition"];

    public required string Name { get; init; }

    public ItemCategory Category { get; init; }

    public string? Subcategory { get; init; }

    public ItemRarity? Rarity { get; init; }

    public bool RequiresAttunement { get; init; }

    public decimal? WeightLb { get; init; }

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

    public int AttackBonus => SumOf(ItemModifierKind.AttackBonus);

    public int DamageBonus => SumOf(ItemModifierKind.DamageBonus);

    public IReadOnlyList<string> Effects { get; init; } = [];

    public IReadOnlyList<ItemModifier> Modifiers { get; init; } = [];

    public IReadOnlyList<string> Description { get; init; } = [];

    public bool IsCustom { get; init; }

    public bool IsConsumable => Category == ItemCategory.Consumable
        || (Subcategory is { } sub && ConsumableSubcategories.Contains(sub, StringComparer.OrdinalIgnoreCase));

    public bool IsStackable => IsConsumable || Category == ItemCategory.AdventuringGear;

    public bool IsEquippable =>
        Category is ItemCategory.Weapon or ItemCategory.Armor or ItemCategory.Shield or ItemCategory.MagicItem
        || (!IsConsumable
            && (Modifiers.Count > 0 || Effects.Count > 0 || ArmorClassBase is not null || DamageDice is not null || RequiresAttunement));

    public bool IsActiveFor(CharacterItem item)
    {
        ArgumentNullException.ThrowIfNull(item);
        return IsActive(item.Equipped, item.Attuned);
    }

    public bool IsActive(bool equipped, bool attuned) => equipped && (!RequiresAttunement || attuned);

    public static EffectiveItem Resolve(ItemTemplate? template, ItemOverrides overrides)
    {
        ArgumentNullException.ThrowIfNull(overrides);

        return new EffectiveItem
        {
            Name = overrides.Name ?? template?.Name ?? UnnamedItem,
            Category = overrides.Category ?? template?.Category ?? ItemCategory.Other,
            Subcategory = string.IsNullOrEmpty(template?.Subcategory) ? null : template.Subcategory,
            Rarity = overrides.Rarity ?? template?.Rarity,
            RequiresAttunement = overrides.RequiresAttunement ?? template?.RequiresAttunement ?? false,
            WeightLb = overrides.WeightLb ?? template?.WeightLb,
            DamageDice = overrides.DamageDice ?? template?.DamageDice,
            DamageType = overrides.DamageType ?? template?.DamageType,
            VersatileDice = overrides.VersatileDice ?? template?.VersatileDice,
            Properties = overrides.Properties ?? template?.Properties ?? [],
            RangeNormal = overrides.RangeNormal ?? template?.RangeNormal,
            RangeLong = overrides.RangeLong ?? template?.RangeLong,
            ArmorClassBase = overrides.ArmorClassBase ?? template?.ArmorClassBase,
            AddDexModifier = overrides.AddDexModifier ?? template?.AddDexModifier ?? false,
            MaxDexBonus = overrides.MaxDexBonus ?? template?.MaxDexBonus,
            StrengthMinimum = overrides.StrengthMinimum ?? template?.StrengthMinimum,
            StealthDisadvantage = overrides.StealthDisadvantage ?? template?.StealthDisadvantage ?? false,
            Modifiers = ResolveModifiers(template, overrides),
            Effects = overrides.Effects ?? template?.Effects ?? [],
            Description = overrides.Description ?? template?.Description ?? [],
            IsCustom = template is null || !overrides.IsEmpty,
        };
    }

    private static IReadOnlyList<ItemModifier> ResolveModifiers(ItemTemplate? template, ItemOverrides overrides)
    {
        var modifiers = overrides.Modifiers ?? template?.Modifiers ?? [];
        if (overrides.AttackBonus is null && overrides.DamageBonus is null)
        {
            return modifiers;
        }

        var result = modifiers.ToList();
        if (overrides.AttackBonus is { } attack)
        {
            result.Add(new ItemModifier(ItemModifierKind.AttackBonus, null, attack));
        }

        if (overrides.DamageBonus is { } damage)
        {
            result.Add(new ItemModifier(ItemModifierKind.DamageBonus, null, damage));
        }

        return result;
    }

    private int SumOf(ItemModifierKind kind) => Modifiers.Where(m => m.Kind == kind).Sum(m => m.Value);
}
