using System.Globalization;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

internal sealed class FormulaEvaluator(IFormulaVariables variables)
{
    public FormulaValue Evaluate(IReadOnlyList<FormulaTerm> terms)
    {
        int min = 0, max = 0, constant = 0;
        var dice = new List<string>();
        var lines = new List<FormulaTermValue>();
        foreach (var term in terms)
        {
            var source = term.Negative ? $"-{term.Source}" : term.Source;
            if (term.Node is FormulaDice node)
            {
                var count = Math.Clamp(Value(node.Count), 0, FormulaLimits.MaxEvaluatedDiceCount);
                var sides = Value(node.Sides);
                if (!FormulaLimits.DiceSides.Contains(sides))
                {
                    throw new InvalidOperationException($"Die size {sides} is not a die.");
                }

                var text = $"{count}d{sides}";
                if (count > 0)
                {
                    min += count;
                    max += count * sides;
                    dice.Add(text);
                }

                lines.Add(new FormulaTermValue(source, text));
                continue;
            }

            var value = term.Negative ? -Value(term.Node) : Value(term.Node);
            min += value;
            max += value;
            constant += value;
            lines.Add(new FormulaTermValue(source, Number(value)));
        }

        return new FormulaValue(min, max, Text(dice, constant), lines);
    }

    private static string Text(List<string> dice, int constant)
    {
        if (dice.Count == 0)
        {
            return Number(constant);
        }

        var text = string.Join("+", dice);
        return constant switch
        {
            0 => text,
            > 0 => $"{text}+{Number(constant)}",
            _ => $"{text}{Number(constant)}",
        };
    }

    private static string Number(int value) => value.ToString(CultureInfo.InvariantCulture);

    private int Value(FormulaNode node) => node switch
    {
        FormulaNumber number => number.Value,
        FormulaName name => Resolve(name.Scope, name.Name),
        FormulaBinary binary => Apply(binary.Operator, Value(binary.Left), Value(binary.Right)),
        FormulaCall { Function: "ceil" } call => Ceiling((FormulaBinary)call.Arguments[0]),
        FormulaCall { Function: "min" } call => call.Arguments.Min(Value),
        FormulaCall call => call.Arguments.Max(Value),
        _ => throw new InvalidOperationException("Dice have no single value."),
    };

    private int Ceiling(FormulaBinary division)
    {
        var divisor = Value(division.Right);
        return divisor == 0 ? 0 : -Floor(-Value(division.Left), divisor);
    }

    private static int Apply(char op, int left, int right) => op switch
    {
        '+' => left + right,
        '-' => left - right,
        '*' => left * right,
        _ => right == 0 ? 0 : Floor(left, right),
    };

    private static int Floor(int left, int right) => (int)Math.Floor(left / (double)right);

    private int Resolve(FormulaScope scope, string name) => name switch
    {
        FormulaVocabulary.HalfClassLevel => variables.Value(scope, FormulaVocabulary.ClassLevel) / 2,
        FormulaVocabulary.HalfClassLevelUp => (variables.Value(scope, FormulaVocabulary.ClassLevel) + 1) / 2,
        _ when name.StartsWith(FormulaVocabulary.ModifierMax, StringComparison.Ordinal) =>
            name[FormulaVocabulary.ModifierMax.Length..^1].Split(',').Max(a => variables.Value(scope, $"{FormulaVocabulary.Modifier}:{a}")),
        _ => variables.Value(scope, name),
    };
}
