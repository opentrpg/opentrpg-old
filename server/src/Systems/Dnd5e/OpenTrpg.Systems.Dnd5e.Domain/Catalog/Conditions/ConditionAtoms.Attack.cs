using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static partial class ConditionAtoms
{
    public const string AttackRangeKey = "attackRange";
    public const string AttackWithKey = "attackWith";
    public const string WeaponPropertyKey = "weaponProperty";
    public const string WeaponCategoryKey = "weaponCategory";
    public const string GripKey = "grip";
    public const string OtherWeaponKey = "otherWeapon";
    public const string AttackAbilityKey = "attackAbility";
    public const string OffHandKey = "offHand";
    public const string CantripKey = "cantrip";
    public const string ItemModeKey = "itemMode";

    private static IEnumerable<ConditionAtom> AttackAtoms() =>
    [
        Named<AttackRange>(AttackRangeKey, () => Strings.ConditionAtomAttackRange, a => a.Range, RangeLabel, RangeText),
        Named<AttackWith>(AttackWithKey, () => Strings.ConditionAtomAttackWith, a => a.With, WithLabel, WithText),
        new(WeaponPropertyKey, ConditionScope.Attack)
        {
            Label = () => Strings.ConditionAtomWeaponProperty,
            Parse = ConditionValues.Index,
            Evaluate = (v, c) => c.Attack?.Properties.Contains(ConditionValues.Text(v)) == true,
            Describe = (v, _) => string.Format(Strings.ConditionTextWeaponProperty, ConditionValues.Text(v)),
            Schema = ConditionValues.IndexSchema,
        },
        Named<WeaponCategory>(WeaponCategoryKey, () => Strings.ConditionAtomWeaponCategory, a => a.Category, CategoryLabel,
            v => string.Format(Strings.ConditionTextWeaponCategory, ConditionValues.Lower(CategoryLabel(v)))),
        Named<WeaponGrip>(GripKey, () => Strings.ConditionAtomGrip, a => a.Grip, GripLabel,
            v => v == WeaponGrip.TwoHanded ? Strings.ConditionTextGripTwoHanded : Strings.ConditionTextGripOneHanded),
        new(OtherWeaponKey, ConditionScope.Attack)
        {
            Label = () => Strings.ConditionAtomOtherWeapon,
            Parse = ConditionValues.Boolean,
            Evaluate = (v, c) => c.Attack is { } attack && attack.OtherWeapon == ConditionValues.Flag(v),
            Describe = (v, negated) => ConditionValues.Flag(v) != negated ? Strings.ConditionTextOtherWeapon : Strings.ConditionTextNoOtherWeapon,
            Schema = ConditionValues.BooleanSchema,
        },
        new(AttackAbilityKey, ConditionScope.Attack)
        {
            Label = () => Strings.ConditionAtomAttackAbility,
            Parse = v => ConditionValues.OneOf(v, Abilities.All),
            Evaluate = (v, c) => c.Attack?.Ability == ConditionValues.Text(v),
            Describe = (v, _) => string.Format(Strings.ConditionTextAttackAbility, BreakdownLabels.Ability(ConditionValues.Text(v))),
            Schema = () => new JsonObject
            {
                ["enum"] = new JsonArray([.. Abilities.All.Select(a => (JsonNode)a)]),
            },
            Values = () => [.. Abilities.All.Select(a => new ConditionValueLabel(a, BreakdownLabels.Ability(a)))],
        },
        Flag(OffHandKey, ConditionScope.Attack, () => Strings.ConditionAtomOffHand, a => a.OffHand, () => Strings.ConditionTextOffHand),
        Flag(CantripKey, ConditionScope.Spell, () => Strings.ConditionAtomCantrip, a => a.Cantrip, () => Strings.CatalogConditionCantrip),
        new(ItemModeKey, ConditionScope.Attack)
        {
            Label = () => Strings.ConditionAtomItemMode,
            Parse = ConditionValues.Index,
            Evaluate = (v, c) => c.Attack?.Mode is { } mode && mode == ConditionValues.Text(v),
            Describe = (v, negated) => string.Format(negated ? Strings.ConditionTextNoItemMode : Strings.ConditionTextItemMode, ConditionValues.Text(v)),
            Schema = ConditionValues.IndexSchema,
            References = v => [new ConditionReference(ConditionReferenceKinds.ItemMode, ConditionValues.Text(v))],
        },
    ];

    private static ConditionAtom Named<T>(string key, Func<string> label, Func<ConditionAttackFacts, T?> read, Func<T, string> valueLabel, Func<T, string> text)
        where T : struct, Enum => new(key, ConditionScope.Attack)
    {
        Label = label,
        Parse = ConditionValues.Named<T>,
        Evaluate = (v, c) => c.Attack is { } attack && read(attack) is { } actual && ConditionValues.Is(v, actual),
        Describe = (v, _) => Enum.TryParse<T>(ConditionValues.Text(v), out var value) ? text(value) : null,
        Schema = ConditionValues.EnumSchema<T>,
        Values = () => ConditionValues.Labels(valueLabel),
    };

    private static ConditionAtom Flag(string key, ConditionScope scope, Func<string> label, Func<ConditionAttackFacts, bool> read, Func<string> text) => new(key, scope)
    {
        Label = label,
        Parse = ConditionValues.True,
        Evaluate = (_, c) => c.Attack is { } attack && read(attack),
        Describe = (_, negated) => negated ? null : text(),
        Schema = ConditionValues.TrueSchema,
    };

    private static string RangeLabel(AttackRange range) => range == AttackRange.Melee ? Strings.ConditionValueMelee : Strings.ConditionValueRanged;

    private static string RangeText(AttackRange range) => range == AttackRange.Melee ? Strings.ConditionTextMelee : Strings.ConditionTextRanged;

    private static string WithLabel(AttackWith with) => with switch
    {
        AttackWith.Weapon => Strings.ConditionValueWeapon,
        AttackWith.Spell => Strings.ConditionValueSpell,
        AttackWith.Unarmed => Strings.ConditionValueUnarmed,
        _ => Strings.ConditionValueNatural,
    };

    private static string WithText(AttackWith with) => with switch
    {
        AttackWith.Weapon => Strings.ConditionTextWeapon,
        AttackWith.Spell => Strings.ConditionTextSpell,
        AttackWith.Unarmed => Strings.ConditionTextUnarmed,
        _ => Strings.ConditionTextNatural,
    };

    private static string CategoryLabel(WeaponCategory category) => category switch
    {
        WeaponCategory.Simple => Strings.ConditionValueSimple,
        WeaponCategory.Martial => Strings.ConditionValueMartial,
        _ => Strings.ConditionValueExotic,
    };

    private static string GripLabel(WeaponGrip grip) => grip == WeaponGrip.TwoHanded ? Strings.ConditionValueTwoHanded : Strings.ConditionValueOneHanded;
}
