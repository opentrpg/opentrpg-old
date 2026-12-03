using System.Globalization;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private string? Expression(string path, string? value) =>
        value is null ? null : FormulaText(path, value, FormulaVocabulary.Character)?.Text;

    private string? RequiredExpression(string path, string? value)
    {
        if (value is null)
        {
            AddError(path, Strings.PackRequiredField);
            return null;
        }

        return Expression(path, value);
    }

    private Formula? FormulaText(string path, string value, FormulaVocabulary vocabulary)
    {
        var result = Formula.Parse(value, vocabulary);
        foreach (var error in result.Errors)
        {
            AddError(path, FormulaMessage(error));
        }

        return result.Formula;
    }

    private string? DiceOnly(string path, string? value, bool required)
    {
        if (value is null)
        {
            if (required)
            {
                AddError(path, Strings.PackRequiredField);
            }

            return null;
        }

        if (Formula.Parse(value, FormulaVocabulary.Character).Formula is { Terms: [{ Node: FormulaDice { Count: FormulaNumber, Sides: FormulaNumber } }] } dice)
        {
            return dice.Text;
        }

        AddError(path, Strings.PackFormulaDiceOnly);
        return null;
    }

    private static string FormulaMessage(FormulaError error)
    {
        var format = error.Kind switch
        {
            FormulaErrorKind.Empty => Strings.PackRequiredField,
            FormulaErrorKind.TooLong => Strings.PackFormulaTooLong,
            FormulaErrorKind.TooDeep => Strings.PackFormulaTooDeep,
            FormulaErrorKind.TooManyTerms => Strings.PackFormulaTooManyTerms,
            FormulaErrorKind.Unexpected => Strings.PackFormulaUnexpected,
            FormulaErrorKind.UnexpectedEnd => Strings.PackFormulaUnexpectedEnd,
            FormulaErrorKind.NumberRange => Strings.PackFormulaNumberRange,
            FormulaErrorKind.DiceCount => Strings.PackFormulaDiceCount,
            FormulaErrorKind.DiceSides => Strings.PackFormulaDiceSides,
            FormulaErrorKind.DicePlacement => Strings.PackFormulaDicePlacement,
            FormulaErrorKind.UnknownName => Strings.PackFormulaUnknownName,
            FormulaErrorKind.UnknownAbility => Strings.PackFormulaUnknownAbility,
            FormulaErrorKind.UnknownChoice => Strings.PackFormulaUnknownChoice,
            FormulaErrorKind.ScopeNotAllowed => Strings.PackFormulaScopeNotAllowed,
            FormulaErrorKind.NameNotInScope => Strings.PackFormulaNameNotInScope,
            FormulaErrorKind.MinMaxArguments => Strings.PackFormulaMinMaxArguments,
            _ => Strings.PackFormulaCeilArgument,
        };
        return string.Format(CultureInfo.CurrentCulture, format, error.Subject, error.Position);
    }
}
