namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

public sealed record FormulaParseResult(Formula? Formula, IReadOnlyList<FormulaError> Errors);

public sealed class Formula
{
    private Formula(string text, IReadOnlyList<FormulaTerm> terms)
    {
        Text = text;
        Terms = terms;
    }

    public string Text { get; }

    public IReadOnlyList<FormulaTerm> Terms { get; }

    public static FormulaParseResult Parse(string? text, FormulaVocabulary vocabulary)
    {
        ArgumentNullException.ThrowIfNull(vocabulary);
        var trimmed = text?.Trim() ?? string.Empty;
        if (trimmed.Length == 0)
        {
            return new FormulaParseResult(null, [new FormulaError(FormulaErrorKind.Empty, string.Empty, 1)]);
        }

        try
        {
            var terms = new FormulaParser(trimmed, vocabulary).Parse();
            return new FormulaParseResult(new Formula(trimmed, terms), []);
        }
        catch (FormulaErrorException error)
        {
            return new FormulaParseResult(null, [error.Error]);
        }
    }

    public static Formula Require(string text, FormulaVocabulary vocabulary) =>
        Parse(text, vocabulary) is { Formula: { } formula }
            ? formula
            : throw new FormatException($"Invalid formula: {text}");

    public FormulaValue Evaluate(IFormulaVariables variables)
    {
        ArgumentNullException.ThrowIfNull(variables);
        return new FormulaEvaluator(variables).Evaluate(Terms);
    }
}
