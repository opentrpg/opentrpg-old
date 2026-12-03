using System.Globalization;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

internal sealed partial class FormulaParser
{
    private FormulaNumber Number()
    {
        var start = _position;
        while (!AtEnd && char.IsAsciiDigit(Current))
        {
            _position++;
        }

        var digits = text[start.._position];
        if (digits.Length > 3 || int.Parse(digits, CultureInfo.InvariantCulture) > FormulaLimits.MaxNumber)
        {
            throw Fail(FormulaErrorKind.NumberRange, digits, start);
        }

        Count();
        return new FormulaNumber(int.Parse(digits, CultureInfo.InvariantCulture));
    }

    private FormulaNode Sides()
    {
        var start = _position;
        if (!AtEnd && char.IsAsciiDigit(Current))
        {
            var number = Number();
            _terms--;
            return FormulaLimits.DiceSides.Contains(number.Value) ? number : throw Fail(FormulaErrorKind.DiceSides, text[start.._position], start);
        }

        var grouped = !AtEnd && Current == '(';
        if (grouped)
        {
            _position++;
        }

        if (!AtEnd && char.IsAsciiLetter(Current) && Name() is FormulaName { Name: FormulaVocabulary.HitDie } name)
        {
            _terms--;
            if (grouped)
            {
                Expect(')');
            }

            return name;
        }

        throw Fail(FormulaErrorKind.DiceSides, text[start..Math.Min(text.Length, Math.Max(_position, start + 1))], start);
    }

    private void Enter()
    {
        if (++_depth > FormulaLimits.MaxDepth)
        {
            throw Fail(FormulaErrorKind.TooDeep, FormulaLimits.MaxDepth.ToString(CultureInfo.InvariantCulture));
        }
    }

    private void Count()
    {
        if (++_terms > FormulaLimits.MaxTerms)
        {
            throw Fail(FormulaErrorKind.TooManyTerms, FormulaLimits.MaxTerms.ToString(CultureInfo.InvariantCulture));
        }
    }

    private void Expect(char expected)
    {
        SkipSpaces();
        if (AtEnd || Current != expected)
        {
            throw Unexpected();
        }

        _position++;
    }

    private void SkipSpaces()
    {
        while (!AtEnd && char.IsWhiteSpace(Current))
        {
            _position++;
        }
    }

    private FormulaErrorException Unexpected() =>
        AtEnd ? Fail(FormulaErrorKind.UnexpectedEnd, string.Empty) : Fail(FormulaErrorKind.Unexpected, Current.ToString());

    private FormulaErrorException Fail(FormulaErrorKind kind, string subject, int? position = null) =>
        new(new FormulaError(kind, subject, (position ?? _position) + 1));
}
