using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Items;

public sealed class ItemOverrides
{
    public string? Name { get; init; }

    public IReadOnlyList<string>? Description { get; init; }

    public ItemCategory? Category { get; init; }

    public string? DamageDice { get; init; }

    public string? DamageType { get; init; }

    public string? VersatileDice { get; init; }

    public IReadOnlyList<string>? Properties { get; init; }

    public int? RangeNormal { get; init; }

    public int? RangeLong { get; init; }

    public int? ArmorClassBase { get; init; }

    public bool? AddDexModifier { get; init; }

    public int? MaxDexBonus { get; init; }

    public int? StrengthMinimum { get; init; }

    public bool? StealthDisadvantage { get; init; }

    public decimal? WeightLb { get; init; }

    public ItemRarity? Rarity { get; init; }

    public bool? RequiresAttunement { get; init; }

    public int? AttackBonus { get; init; }

    public int? DamageBonus { get; init; }

    public IReadOnlyList<string>? Effects { get; init; }

    public IReadOnlyList<ItemModifier>? Modifiers { get; init; }

    public bool IsEmpty =>
        Name is null && Description is null && Category is null && DamageDice is null && DamageType is null
        && VersatileDice is null && Properties is null && RangeNormal is null && RangeLong is null
        && ArmorClassBase is null && AddDexModifier is null && MaxDexBonus is null && StrengthMinimum is null
        && StealthDisadvantage is null && WeightLb is null && Rarity is null && RequiresAttunement is null
        && AttackBonus is null && DamageBonus is null && Effects is null && Modifiers is null;

    public static ItemOverrides None() => new();

    public ItemOverrides Copy() => new()
    {
        Name = Name,
        Description = Description?.ToArray(),
        Category = Category,
        DamageDice = DamageDice,
        DamageType = DamageType,
        VersatileDice = VersatileDice,
        Properties = Properties?.ToArray(),
        RangeNormal = RangeNormal,
        RangeLong = RangeLong,
        ArmorClassBase = ArmorClassBase,
        AddDexModifier = AddDexModifier,
        MaxDexBonus = MaxDexBonus,
        StrengthMinimum = StrengthMinimum,
        StealthDisadvantage = StealthDisadvantage,
        WeightLb = WeightLb,
        Rarity = Rarity,
        RequiresAttunement = RequiresAttunement,
        AttackBonus = AttackBonus,
        DamageBonus = DamageBonus,
        Effects = Effects?.ToArray(),
        Modifiers = Modifiers?.ToArray(),
    };

    public ItemOverrides Normalize()
    {
        var name = Text(Name, ItemLimits.NameMaxLength, Strings.LabelName);
        var damageDice = Text(DamageDice, ItemLimits.DiceMaxLength, Strings.LabelDamageDice);
        var damageType = Text(DamageType, ItemLimits.DamageTypeMaxLength, Strings.LabelDamageType);
        var versatileDice = Text(VersatileDice, ItemLimits.DiceMaxLength, Strings.LabelVersatileDice);
        if (Category is { } category && !Enum.IsDefined(category))
        {
            throw DomainException.RuleViolation(Strings.ItemCategoryInvalid);
        }

        if (Rarity is { } rarity && !Enum.IsDefined(rarity))
        {
            throw DomainException.RuleViolation(Strings.ItemRarityInvalid);
        }

        Range(RangeNormal, 0, ItemLimits.MaxRange, Strings.LabelRangeNormal);
        Range(RangeLong, 0, ItemLimits.MaxRange, Strings.LabelRangeLong);
        Range(ArmorClassBase, 0, ItemLimits.MaxArmorClass, Strings.LabelArmorClassBase);
        Range(MaxDexBonus, 0, ItemLimits.MaxDexBonus, Strings.LabelMaxDexBonus);
        Range(StrengthMinimum, 0, ItemLimits.MaxStrengthMinimum, Strings.LabelStrengthMinimum);
        Range(AttackBonus, ItemLimits.MinBonus, ItemLimits.MaxBonus, Strings.LabelAttackBonus);
        Range(DamageBonus, ItemLimits.MinBonus, ItemLimits.MaxBonus, Strings.LabelDamageBonus);
        if (WeightLb is < 0 or > ItemLimits.MaxWeightLb)
        {
            throw DomainException.RuleViolation(string.Format(Strings.ItemWeightRange, ItemLimits.MaxWeightLb));
        }

        var modifiers = ItemModifier.NormalizeAll(Modifiers);

        return new ItemOverrides
        {
            Name = name,
            Description = List(Description, ItemLimits.DescriptionEntryMaxLength, Strings.LabelDescription),
            Category = Category,
            DamageDice = damageDice,
            DamageType = damageType,
            VersatileDice = versatileDice,
            Properties = List(Properties, ItemLimits.PropertyMaxLength, Strings.LabelProperties),
            RangeNormal = RangeNormal,
            RangeLong = RangeLong,
            ArmorClassBase = ArmorClassBase,
            AddDexModifier = AddDexModifier,
            MaxDexBonus = MaxDexBonus,
            StrengthMinimum = StrengthMinimum,
            StealthDisadvantage = StealthDisadvantage,
            WeightLb = WeightLb,
            Rarity = Rarity,
            RequiresAttunement = RequiresAttunement,
            AttackBonus = AttackBonus,
            DamageBonus = DamageBonus,
            Effects = List(Effects, ItemLimits.EffectMaxLength, Strings.LabelEffects),
            Modifiers = modifiers,
        };
    }

    private static string? Text(string? value, int maxLength, string label)
    {
        var trimmed = value?.Trim();
        if (trimmed is { Length: > 0 } && trimmed.Length > maxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.LabelTextTooLong, label, maxLength));
        }

        return string.IsNullOrEmpty(trimmed) ? null : trimmed;
    }

    private static IReadOnlyList<string>? List(IReadOnlyList<string>? values, int entryMaxLength, string label)
    {
        if (values is null)
        {
            return null;
        }

        var result = values.Select(v => v?.Trim()).Where(v => !string.IsNullOrEmpty(v)).Cast<string>().ToArray();
        if (result.Length > ItemLimits.MaxListEntries || result.Any(v => v.Length > entryMaxLength))
        {
            throw DomainException.RuleViolation(
                string.Format(Strings.LabelListTooLong, label, ItemLimits.MaxListEntries, entryMaxLength));
        }

        return result.Length == 0 ? null : result;
    }

    private static void Range(int? value, int min, int max, string label)
    {
        if (value is { } v && (v < min || v > max))
        {
            throw DomainException.RuleViolation(string.Format(Strings.LabelRange, label, min, max));
        }
    }
}
