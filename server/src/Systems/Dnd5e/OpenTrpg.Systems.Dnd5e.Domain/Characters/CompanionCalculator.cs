using System.Globalization;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class CompanionCalculator
{
    public static string BeastArmorClassLabel => Strings.SheetCompanionBeastArmorClassLabel;
    public static string BeastHitPointsLabel => Strings.SheetCompanionBeastHitPointsLabel;
    public static string BeastBonusLabel => Strings.SheetCompanionBeastBonusLabel;
    public static string BeastAttackLabel => Strings.SheetCompanionBeastAttackLabel;
    public static string BeastDamageLabel => Strings.SheetCompanionBeastDamageLabel;
    public static string CharacterProficiencyLabel => Strings.SheetCompanionCharacterProficiencyLabel;
    public static string FeatureBonusLabel => Strings.SheetCompanionFeatureBonusLabel;
    public static string CreatureModifierLabel => Strings.SheetCompanionCreatureModifierLabel;

    public static CompanionStatBlock Calculate(
        CompanionBeast beast,
        CompanionRule rule,
        string classIndex,
        int classLevel,
        int proficiencyBonus,
        int? hitPointsMaxOverride = null,
        CompanionContext? context = null)
    {
        ArgumentNullException.ThrowIfNull(beast);
        ArgumentNullException.ThrowIfNull(rule);

        var addProficiency = rule.ProficiencyBonusFromCharacter;
        var bonuses = rule.Bonuses;
        var armor = new BreakdownBuilder().Add(BreakdownSources.Base, BeastArmorClassLabel, beast.ArmorClass);
        if (addProficiency)
        {
            armor.Add(BreakdownSources.Proficiency, CharacterProficiencyLabel, proficiencyBonus);
        }

        AddBonus(armor, bonuses.ArmorClass, proficiencyBonus);

        var hitPoints = rule.HitPointsTerms is { } terms
            ? HitPointsFormula(terms, beast, classIndex, classLevel, context)
            : new BreakdownBuilder().Add(BreakdownSources.Base, BeastHitPointsLabel, beast.HitPoints);
        if (rule.HitPointsTerms is null && rule.HitPointsPerClassLevel is { } perLevel && perLevel * classLevel > beast.HitPoints)
        {
            hitPoints.SetTo(BreakdownSources.Class, string.Format(Strings.SheetCompanionHpPerClassLevel, perLevel, BreakdownLabels.Class(classIndex).ToLowerInvariant(), classLevel), perLevel * classLevel);
        }

        if (hitPointsMaxOverride is { } maxOverride)
        {
            hitPoints.SetTo(BreakdownSources.Override, BreakdownLabels.ManualAdjustment, maxOverride);
        }

        var saves = Proficient(beast.SavingThrows, addProficiency, proficiencyBonus);
        if (bonuses.SavingThrows is { } saveBonus)
        {
            foreach (var ability in Abilities.All)
            {
                var builder = saves.TryGetValue(ability, out var proficient)
                    ? new BreakdownBuilder().AddAll(proficient.Parts)
                    : new BreakdownBuilder().Add(BreakdownSources.Ability, CreatureModifierLabel, beast.Modifier(ability));
                saves[ability] = AddBonus(builder, saveBonus, proficiencyBonus).Build();
            }
        }

        return new CompanionStatBlock(
            armor.Build(),
            (rule.HitPointsTerms is null ? hitPoints : hitPoints.Clamp(1, CharacterCompanion.MaxHitPoints, BreakdownLabels.MinimumOf(1))).Build(),
            saves,
            Proficient(beast.Skills, addProficiency, proficiencyBonus),
            beast.Actions.Select(a => Attack(a, rule.AttackBonusFromCharacter, proficiencyBonus, bonuses)).ToList());
    }

    private static BreakdownBuilder AddBonus(BreakdownBuilder builder, string? bonus, int proficiencyBonus)
    {
        if (bonus is not null)
        {
            builder.Add(
                bonus == CompanionBonuses.ProficiencyBonus ? BreakdownSources.Proficiency : BreakdownSources.Feature,
                bonus == CompanionBonuses.ProficiencyBonus ? CharacterProficiencyLabel : FeatureBonusLabel,
                CompanionBonuses.Resolve(bonus, proficiencyBonus));
        }

        return builder;
    }

    private static BreakdownBuilder HitPointsFormula(IReadOnlyList<CompanionHitPointsTerm> terms, CompanionBeast beast, string classIndex, int classLevel, CompanionContext? context)
    {
        var builder = new BreakdownBuilder();
        var className = BreakdownLabels.Class(classIndex).ToLowerInvariant();
        foreach (var term in terms)
        {
            string Times(string label, int value) => term.Factor == 1 ? string.Format(Strings.SheetCompanionTerm, label, value) : string.Format(Strings.SheetCompanionTermFactor, term.Factor, label, value);
            switch (term.Symbol)
            {
                case CompanionHitPointsTerm.Beast:
                    builder.Add(BreakdownSources.Base, BeastHitPointsLabel, beast.HitPoints);
                    break;
                case CompanionHitPointsTerm.Constant:
                    builder.Add(BreakdownSources.Feature, FeatureBonusLabel, term.Factor);
                    break;
                case "characterLevel":
                    var level = context?.CharacterLevel ?? classLevel;
                    builder.Add(BreakdownSources.Class, Times(Strings.SheetCompanionCharacterLevel, level), term.Factor * level);
                    break;
                case "classLevel":
                    builder.Add(BreakdownSources.Class, Times(string.Format(Strings.SheetCompanionClassLevel, className), classLevel), term.Factor * classLevel);
                    break;
                case "halfClassLevel":
                    builder.Add(BreakdownSources.Class, Times(string.Format(Strings.SheetCompanionHalfClassLevel, className), classLevel / 2), term.Factor * (classLevel / 2));
                    break;
                default:
                    var ability = term.Symbol["mod:".Length..];
                    var modifier = context?.Modifier(ability) ?? 0;
                    builder.Add(BreakdownSources.Ability, Times(string.Format(Strings.SheetCompanionCharacterAbility, BreakdownLabels.Ability(ability)), modifier), term.Factor * modifier);
                    break;
            }
        }

        return builder;
    }

    private static Dictionary<string, ValueBreakdown> Proficient(IReadOnlyDictionary<string, int> values, bool addProficiency, int proficiencyBonus) =>
        values.ToDictionary(
            v => v.Key,
            v =>
            {
                var builder = new BreakdownBuilder().Add(BreakdownSources.Base, BeastBonusLabel, v.Value);
                if (addProficiency)
                {
                    builder.Add(BreakdownSources.Proficiency, CharacterProficiencyLabel, proficiencyBonus);
                }

                return builder.Build();
            },
            StringComparer.Ordinal);

    private static CompanionAttack Attack(CompanionBeastAction action, bool addProficiency, int proficiencyBonus, CompanionBonuses bonuses)
    {
        if (action.AttackBonus is not { } bonus)
        {
            return new CompanionAttack(action.Name, action.Description, null, action.Damage, null, action.IsMultiattack);
        }

        var attack = new BreakdownBuilder().Add(BreakdownSources.Base, BeastAttackLabel, bonus);
        if (addProficiency)
        {
            attack.Add(BreakdownSources.Proficiency, CharacterProficiencyLabel, proficiencyBonus);
        }

        AddBonus(attack, bonuses.Attack, proficiencyBonus);

        if (action.Damage.Count == 0)
        {
            return new CompanionAttack(action.Name, action.Description, attack.Build(), [], null, action.IsMultiattack);
        }

        var (dice, flat) = SplitDice(action.Damage[0].Dice);
        var damageBonus = new BreakdownBuilder().Add(BreakdownSources.Base, BeastDamageLabel, flat);
        if (addProficiency)
        {
            damageBonus.Add(BreakdownSources.Proficiency, CharacterProficiencyLabel, proficiencyBonus);
        }

        AddBonus(damageBonus, bonuses.Damage, proficiencyBonus);

        var damage = action.Damage.ToList();
        damage[0] = damage[0] with { Dice = JoinDice(dice, damageBonus.Total) };
        return new CompanionAttack(action.Name, action.Description, attack.Build(), damage, damageBonus.Build(), action.IsMultiattack);
    }

    public static (string Dice, int Flat) SplitDice(string dice)
    {
        var compact = dice.Replace(" ", string.Empty, StringComparison.Ordinal);
        var match = DicePattern().Match(compact);
        if (!match.Success)
        {
            return (compact, 0);
        }

        var flat = match.Groups[2].Success ? int.Parse(match.Groups[2].Value, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture) : 0;
        return (match.Groups[1].Value, flat);
    }

    private static string JoinDice(string dice, int flat) => flat switch
    {
        > 0 => $"{dice}+{flat}",
        < 0 => $"{dice}{flat}",
        _ => dice,
    };

    [GeneratedRegex(@"^(\d*d\d+)([+-]\d+)?$", RegexOptions.CultureInvariant)]
    private static partial Regex DicePattern();
}
