using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record DicePart(string Label, string Text);

public sealed record DiceBreakdown(string Text, IReadOnlyList<DicePart> Parts);

public sealed record ResourceSpend(int Max, ResourceOnMiss OnMiss);

public enum ResourceOnMiss
{
    Spend,
    Keep,
}

public static class ResourceRegain
{
    public const string All = "All";
    public const string Half = "Half";
    public const int TextMaxLength = 200;

    public static string? Evaluate(string? regain, IFormulaVariables variables) => regain switch
    {
        null or All => null,
        Half => Half,
        _ => ResourceFormulas.Parse(regain)?.Evaluate(variables).Text,
    };

    public static int Amount(string? regain, int max, IDiceRoller dice)
    {
        ArgumentNullException.ThrowIfNull(dice);
        return regain switch
        {
            null or All => max,
            Half => Math.Max(1, max / 2),
            _ => Formula.Parse(regain, ResourceFormulas.DiceOnly).Formula is { } formula ? Math.Max(0, Roll(formula, dice)) : max,
        };
    }

    private static int Roll(Formula formula, IDiceRoller dice) =>
        formula.Terms.Sum(term => (term.Negative ? -1 : 1) * term.Node switch
        {
            FormulaDice { Count: FormulaNumber count, Sides: FormulaNumber sides } => Enumerable.Range(0, count.Value).Sum(_ => dice.Roll(sides.Value)),
            FormulaNumber number => number.Value,
            _ => 0,
        });
}
