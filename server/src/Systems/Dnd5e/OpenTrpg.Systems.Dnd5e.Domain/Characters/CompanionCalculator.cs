using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class CompanionCalculator
{
    public static CompanionStatBlock Calculate(
        CompanionRule rule,
        CompanionVariables variables,
        string classIndex,
        CompanionHitDiceRoll? roll = null,
        int? hitPointsMaxOverride = null)
    {
        ArgumentNullException.ThrowIfNull(rule);
        ArgumentNullException.ThrowIfNull(variables);
        var beast = variables.Self;
        var context = new Context(rule, variables, classIndex);

        var armor = context.Stat(rule.Stats.ArmorClass) ?? new BreakdownBuilder().Add(BreakdownSources.Base, Strings.SheetCompanionBeastArmorClassLabel, beast.ArmorClass);
        var (hitPoints, hitDice) = HitPoints(context, roll ?? new CompanionHitDiceRoll(false, null, null));
        hitPoints.Clamp(1, CharacterCompanion.MaxHitPoints, BreakdownLabels.MinimumOf(1));
        if (hitPointsMaxOverride is { } maxOverride)
        {
            hitPoints.SetTo(BreakdownSources.Override, BreakdownLabels.ManualAdjustment, maxOverride);
        }

        var saveBonus = context.Evaluate(rule.Stats.Saves);
        var saves = new Dictionary<string, ValueBreakdown>(StringComparer.Ordinal);
        foreach (var ability in Abilities.All)
        {
            var builder = beast.SavingThrows.TryGetValue(ability, out var save)
                ? new BreakdownBuilder().Add(BreakdownSources.Base, Strings.SheetCompanionBeastBonusLabel, save + variables.Modifier(ability) - beast.Modifier(ability))
                : new BreakdownBuilder().Add(BreakdownSources.Ability, Strings.SheetCompanionCreatureModifierLabel, variables.Modifier(ability));
            saves[ability] = context.AddTo(builder, saveBonus).Build();
        }

        var speeds = beast.Speeds.ToDictionary(
            s => s.Key,
            s => new BreakdownBuilder().Add(BreakdownSources.Base, BreakdownLabels.BaseSpeed, s.Value).Build(),
            StringComparer.Ordinal);
        foreach (var (mode, text) in rule.Stats.Speed)
        {
            if (context.Stat(text) is { } speed)
            {
                speeds[mode] = speed.Clamp(0, int.MaxValue, BreakdownLabels.Minimum).Build();
            }
        }

        var saveDc = context.Stat(rule.Stats.SaveDc)?.Build();
        var damageBonus = context.Evaluate(rule.Stats.DamageBonus);
        var attackBonus = context.Stat(rule.Stats.AttackBonus)?.Build();
        return new CompanionStatBlock(
            armor.Build(),
            hitPoints.Build(),
            saves,
            beast.Skills.ToDictionary(s => s.Key, s => new BreakdownBuilder().Add(BreakdownSources.Base, Strings.SheetCompanionBeastBonusLabel, s.Value).Build(), StringComparer.Ordinal),
            [.. beast.Actions.Select(a => Attack(context, a, attackBonus, damageBonus, saveDc))])
        {
            Abilities = Abilities.All.ToDictionary(a => a, variables.Score, StringComparer.Ordinal),
            Speeds = speeds,
            SaveDc = saveDc,
            HitDice = hitDice,
        };
    }

    private sealed record Context(CompanionRule Rule, CompanionVariables Variables, string ClassIndex)
    {
        public Formula? Parse(string? text) => text is null ? null : Formula.Parse(text, Rule.Vocabulary).Formula;

        public (Formula Formula, FormulaValue Value)? Evaluate(string? text) =>
            Parse(text) is { } formula ? (formula, formula.Evaluate(Variables)) : null;

        public BreakdownBuilder? Stat(string? text) =>
            Evaluate(text) is { } evaluated ? AddTo(new BreakdownBuilder(), evaluated) : null;

        public BreakdownBuilder AddTo(BreakdownBuilder builder, (Formula Formula, FormulaValue Value)? evaluated)
        {
            if (evaluated is { } value)
            {
                CompanionTermLabels.AddTerms(builder, value.Formula, value.Value, ClassIndex, Variables.Ability);
            }

            return builder;
        }
    }
}
