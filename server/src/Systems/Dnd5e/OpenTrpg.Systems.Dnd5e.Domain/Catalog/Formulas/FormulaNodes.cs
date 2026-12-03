namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

public abstract record FormulaNode;

public sealed record FormulaNumber(int Value) : FormulaNode;

public sealed record FormulaName(FormulaScope Scope, string Name) : FormulaNode;

public sealed record FormulaDice(FormulaNode Count, FormulaNode Sides) : FormulaNode;

public sealed record FormulaBinary(char Operator, FormulaNode Left, FormulaNode Right) : FormulaNode;

public sealed record FormulaCall(string Function, IReadOnlyList<FormulaNode> Arguments) : FormulaNode;

public sealed record FormulaTerm(bool Negative, FormulaNode Node, string Source);
