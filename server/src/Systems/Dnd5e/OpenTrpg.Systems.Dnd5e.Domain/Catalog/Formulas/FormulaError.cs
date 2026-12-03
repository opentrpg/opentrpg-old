namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

public enum FormulaErrorKind
{
    Empty,
    TooLong,
    TooDeep,
    TooManyTerms,
    Unexpected,
    UnexpectedEnd,
    NumberRange,
    DiceCount,
    DiceSides,
    DicePlacement,
    UnknownName,
    UnknownAbility,
    UnknownChoice,
    ScopeNotAllowed,
    NameNotInScope,
    MinMaxArguments,
    CeilArgument,
}

public sealed record FormulaError(FormulaErrorKind Kind, string Subject, int Position);

internal sealed class FormulaErrorException(FormulaError error) : Exception(error.Kind.ToString())
{
    public FormulaError Error { get; } = error;
}
