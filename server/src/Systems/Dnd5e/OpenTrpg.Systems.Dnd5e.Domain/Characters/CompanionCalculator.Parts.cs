using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using System.Globalization;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class CompanionCalculator
{
    public static int AverageDie(int sides) => sides / 2 + 1;

    private static (BreakdownBuilder Builder, CompanionHitDice? Dice) HitPoints(Context context, CompanionHitDiceRoll roll)
    {
        var formula = context.Parse(context.Rule.Stats.HitPoints ?? CompanionRule.HitPointsDefault)
            ?? Formula.Require(CompanionRule.HitPointsDefault, context.Rule.Vocabulary);
        var value = formula.Evaluate(context.Variables);
        var dice = new List<(int Index, int Count, int Sides)>();
        for (var i = 0; i < formula.Terms.Count; i++)
        {
            if (formula.Terms[i].Node is FormulaDice && DiceText().Match(value.Terms[i].Value) is { Success: true } match && match.Groups[1].Value != "0")
            {
                dice.Add((i, int.Parse(match.Groups[1].Value, CultureInfo.InvariantCulture), int.Parse(match.Groups[2].Value, CultureInfo.InvariantCulture)));
            }
        }

        var builder = new BreakdownBuilder();
        var count = dice.Sum(d => d.Count);
        var max = dice.Sum(d => d.Count * d.Sides);
        var rolled = roll.Roll && roll.Rolled is { } total && roll.RolledCount is { } rolledCount && rolledCount <= count ? (total, rolledCount) : ((int, int)?)null;
        var pending = roll.Roll && count > 0 && rolled?.Item2 != count;
        for (var i = 0; i < formula.Terms.Count; i++)
        {
            var die = dice.FirstOrDefault(d => d.Index == i);
            if (die.Count == 0 && formula.Terms[i].Node is FormulaDice)
            {
                continue;
            }

            if (die.Count == 0)
            {
                var (source, label) = CompanionTermLabels.Label(formula.Terms[i], context.ClassIndex, context.Variables.Ability);
                builder.Add(source, label, int.TryParse(value.Terms[i].Value, out var number) ? number : 0);
            }
            else if (rolled is { } done && die.Index == dice[0].Index)
            {
                var average = dice.Sum(d => d.Count * AverageDie(d.Sides)) * (count - done.Item2) / Math.Max(1, count);
                builder.Add(BreakdownSources.Base, string.Format(Strings.SheetCompanionHitDiceRolled, value.Terms[i].Value), done.Item1 + average);
            }
            else if (rolled is null)
            {
                builder.Add(BreakdownSources.Base, string.Format(Strings.SheetCompanionHitDiceAverage, value.Terms[i].Value), die.Count * AverageDie(die.Sides));
            }
        }

        var text = string.Join("+", dice.Select(d => $"{d.Count}d{d.Sides}"));
        return (builder, count == 0 ? null : new CompanionHitDice(text, count, max, pending));
    }

    private static CompanionAttack Attack(Context context, CompanionBeastAction action, ValueBreakdown? attackBonus, (Formula Formula, FormulaValue Value)? damageBonus, ValueBreakdown? saveDc)
    {
        var save = action.Save is { } original && saveDc is not null ? original with { Dc = saveDc.Total } : action.Save;
        var attack = action.AttackBonus is not { } bonus ? null
            : attackBonus ?? new BreakdownBuilder().Add(BreakdownSources.Base, Strings.SheetCompanionBeastAttackLabel, bonus).Build();
        if (action.Damage.Count == 0)
        {
            return new CompanionAttack(action.Name, action.Description, attack, [], null, action.IsMultiattack) { Save = save, Usage = action.Usage };
        }

        var (_, firstFlat) = SplitDice(action.Damage[0].Dice);
        var extra = context.AddTo(new BreakdownBuilder(), damageBonus).Build();
        var breakdown = new BreakdownBuilder().Add(BreakdownSources.Base, Strings.SheetCompanionBeastDamageLabel, firstFlat).AddAll(extra.Parts).Build();
        var damage = action.Damage
            .Select(d => SplitDice(d.Dice) is var (dice, flat) ? d with { Dice = JoinDice(dice, flat + extra.Total) } : d)
            .ToList();
        return new CompanionAttack(action.Name, action.Description, attack, damage, breakdown, action.IsMultiattack) { Save = save, Usage = action.Usage };
    }

    public static (string Dice, int Flat) SplitDice(string dice)
    {
        ArgumentNullException.ThrowIfNull(dice);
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

    [GeneratedRegex(@"^(\d+)d(\d+)$", RegexOptions.CultureInvariant)]
    private static partial Regex DiceText();
}
