namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

public sealed record FormulaTermValue(string Source, string Value);

public sealed record FormulaValue(int Min, int Max, string Text, IReadOnlyList<FormulaTermValue> Terms)
{
    public bool IsFixed => Min == Max && !Text.Contains('d', StringComparison.Ordinal);
}
