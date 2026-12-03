using System.Globalization;
using System.Text;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class CombatCalculator
{
    public static string UnarmedStrikeName => Strings.SheetUnarmedStrikeName;
    public const string UnarmedDamageType = "Bludgeoning";

    public const string SimpleWeapons = "simple-weapons";
    public const string MartialWeapons = "martial-weapons";

    public const int ArcaneRecoveryMaxSlotLevel = 5;

    public const int NaturalRecoveryMaxSlotLevel = 5;

    public const int DivineSmiteMaxDice = 5;

    private const string Finesse = "finesse";
    private const string Ammunition = "ammunition";
    private const string Heavy = "heavy";
    private const string TwoHanded = "two-handed";
    private const string FirearmProperty = "firearm";
    private const string Reach = "reach";

    private static readonly HashSet<string> SmallSizes = new(StringComparer.OrdinalIgnoreCase) { "tiny", "small" };

    public static IReadOnlyList<AttackValue> Attacks(Dnd5eCharacter character, CharacterSheet sheet, IEnumerable<EquippedWeapon> weapons)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(sheet);
        ArgumentNullException.ThrowIfNull(weapons);
        return new AttackRun(character, sheet, weapons).Build();
    }
    public static string FormatDamage(string dice, int bonus) => bonus switch
    {
        0 => dice,
        > 0 => $"{dice}+{bonus.ToString(CultureInfo.InvariantCulture)}",
        _ => $"{dice}{bonus.ToString(CultureInfo.InvariantCulture)}",
    };

    public static (int? Die, MartialArtsRule? Rule) MartialArtsOf(Dnd5eCharacter character, IEnumerable<FeatureModifier> modifiers)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(modifiers);
        return modifiers
            .Where(m => m.Kind == ItemModifierKind.MartialArts && m.MartialArts is not null)
            .Select(m => (Die: m.MartialArts!.DieAt(m.ClassIndex is { } classIndex ? ClassLevel(character, classIndex) : character.TotalLevel), Rule: m.MartialArts))
            .Where(m => m.Die is not null)
            .OrderByDescending(m => m.Die)
            .Select(m => ((int?)m.Die, (MartialArtsRule?)m.Rule))
            .FirstOrDefault();
    }

    public static int RageDamageBonus(int barbarianLevel) => barbarianLevel >= 16 ? 4 : barbarianLevel >= 9 ? 3 : 2;

    public static int BrutalCriticalDice(int barbarianLevel) => barbarianLevel >= 17 ? 3 : barbarianLevel >= 13 ? 2 : barbarianLevel >= 9 ? 1 : 0;

    public static int AuraRange(int paladinLevel) => paladinLevel >= 18 ? 30 : paladinLevel >= 6 ? 10 : 0;

    public static int ArcaneRecoveryLevels(int wizardLevel) => Math.Max(0, (wizardLevel + 1) / 2);

    public static string DivineSmiteDice(int slotLevel) =>
        $"{Math.Clamp(slotLevel + 1, 2, DivineSmiteMaxDice).ToString(CultureInfo.InvariantCulture)}d8";

    public static int ClassLevel(Dnd5eCharacter character, string classIndex)
    {
        ArgumentNullException.ThrowIfNull(character);
        return character.Classes.FirstOrDefault(c => c.ClassIndex == classIndex)?.Level ?? 0;
    }

    public static bool IsRanged(EffectiveItem item)
    {
        ArgumentNullException.ThrowIfNull(item);
        return HasProperty(item, Ammunition)
            || (item.Subcategory?.Contains("Ranged", StringComparison.OrdinalIgnoreCase) ?? false);
    }

    private static bool IsProficient(HashSet<string> weaponKeys, EquippedWeapon weapon)
    {
        if (weaponKeys.Count == 0)
        {
            return false;
        }

        if (ProficiencyKeys.WeaponGroups(weapon.Item.Subcategory, weapon.Item.Properties).Any(weaponKeys.Contains))
        {
            return true;
        }

        return WeaponKeys(weapon).Any(weaponKeys.Contains);
    }

    private static IEnumerable<string> WeaponKeys(EquippedWeapon weapon)
    {
        foreach (var key in new[] { weapon.TemplateIndex, weapon.Item.Name }.Where(k => !string.IsNullOrWhiteSpace(k)).Select(k => Slug(k!)))
        {
            yield return key;
            yield return key + "s";
            var dash = key.IndexOf('-', StringComparison.Ordinal);
            if (dash > 0)
            {
                yield return key[..dash] + "s" + key[dash..];
            }
        }
    }

    private static bool IsMonkWeapon(EquippedWeapon weapon, MartialArtsRule rule)
    {
        var item = weapon.Item;
        if (rule.Weapons.Contains(weapon.TemplateIndex ?? string.Empty, StringComparer.Ordinal) || rule.Weapons.Contains(Slug(item.Name), StringComparer.Ordinal))
        {
            return true;
        }

        return rule.SimpleMelee
            && string.Equals(item.Subcategory, "Simple Melee", StringComparison.OrdinalIgnoreCase)
            && !HasProperty(item, Heavy)
            && !HasProperty(item, TwoHanded);
    }

    private static string? AtLeastDie(string? dice, int die)
    {
        if (string.IsNullOrWhiteSpace(dice))
        {
            return $"1d{die}";
        }

        var parts = dice.Trim().Split('d');
        return parts.Length == 2 && parts[0] == "1" && int.TryParse(parts[1], NumberStyles.None, CultureInfo.InvariantCulture, out var sides) && sides < die
            ? $"1d{die}"
            : dice;
    }

    public static bool ConditionHolds(string? condition, WeaponContext? weapon, bool versatileGrip) => condition switch
    {
        null => true,
        _ when weapon is null => false,
        ModifierConditions.RangedWeapon => weapon.Ranged,
        ModifierConditions.OneHandedMeleeNoOtherWeapon => !weapon.Ranged && !weapon.TwoHanded && !weapon.OtherWeaponEquipped && !versatileGrip,
        ModifierConditions.TwoHandedMelee => !weapon.Ranged && (weapon.TwoHanded || versatileGrip),
        ModifierConditions.Firearm => weapon.Firearm,
        _ => false,
    };

    private static List<BreakdownPart> FeatureParts(IEnumerable<FeatureModifier> modifiers, WeaponContext? weapon, bool versatileGrip) =>
        modifiers
            .Where(m => ConditionHolds(m.Condition, weapon, versatileGrip))
            .SelectMany(m => m.ValueParts)
            .ToList();

    private static List<BreakdownPart> ItemBonuses(IEnumerable<AppliedItemEffect> effects) =>
        effects
            .GroupBy(e => e.ItemName, StringComparer.Ordinal)
            .Select(g => new BreakdownPart(BreakdownSources.Item, g.Key, g.Sum(e => e.Value)))
            .Where(p => p.Value != 0)
            .ToList();

    private static string? FormatRange(int? normal, int? @long) => (normal, @long) switch
    {
        ({ } n, { } l) => $"{n}/{l}",
        ({ } n, null) => n.ToString(CultureInfo.InvariantCulture),
        _ => null,
    };

    private static bool HasProperty(EffectiveItem item, string property) =>
        item.Properties.Any(p => Slug(p) == property);

    private static string Slug(string value)
    {
        var builder = new StringBuilder(value.Length);
        foreach (var c in value.Trim().ToLowerInvariant())
        {
            if (char.IsLetterOrDigit(c))
            {
                builder.Append(c);
            }
            else if (builder.Length > 0 && builder[^1] != '-')
            {
                builder.Append('-');
            }
        }

        return builder.ToString().TrimEnd('-');
    }
}
