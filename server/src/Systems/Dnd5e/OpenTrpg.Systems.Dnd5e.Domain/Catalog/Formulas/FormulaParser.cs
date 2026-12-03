using System.Globalization;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

internal sealed partial class FormulaParser(string text, FormulaVocabulary vocabulary)
{
    private int _position;
    private int _depth;
    private int _terms;

    private bool AtEnd => _position >= text.Length;

    private char Current => text[_position];

    public List<FormulaTerm> Parse()
    {
        if (text.Length > FormulaLimits.MaxLength)
        {
            throw Fail(FormulaErrorKind.TooLong, FormulaLimits.MaxLength.ToString(CultureInfo.InvariantCulture));
        }

        var terms = new List<FormulaTerm>();
        var negative = false;
        while (true)
        {
            SkipSpaces();
            var start = _position;
            var node = Term(allowDice: !negative);
            terms.Add(new FormulaTerm(negative, node, text[start.._position].Trim()));
            SkipSpaces();
            if (AtEnd)
            {
                return terms;
            }

            if (Current is not ('+' or '-'))
            {
                throw Unexpected();
            }

            negative = Current == '-';
            _position++;
        }
    }

    private FormulaNode Sum()
    {
        SkipSpaces();
        var left = Term(allowDice: false);
        SkipSpaces();
        while (!AtEnd && Current is '+' or '-')
        {
            var op = Current;
            _position++;
            SkipSpaces();
            left = new FormulaBinary(op, left, Term(allowDice: false));
            SkipSpaces();
        }

        return left;
    }

    private FormulaNode Term(bool allowDice)
    {
        var start = _position;
        var left = Factor(allowDice);
        SkipSpaces();
        while (!AtEnd && Current is '*' or '/')
        {
            if (left is FormulaDice)
            {
                throw Fail(FormulaErrorKind.DicePlacement, text[start.._position].Trim(), start);
            }

            var op = Current;
            _position++;
            SkipSpaces();
            left = new FormulaBinary(op, left, Factor(allowDice: false));
            SkipSpaces();
        }

        return left;
    }

    private FormulaNode Factor(bool allowDice)
    {
        if (AtEnd)
        {
            throw Fail(FormulaErrorKind.UnexpectedEnd, string.Empty);
        }

        var start = _position;
        FormulaNode count;
        if (Current == '(')
        {
            count = Group();
        }
        else if (char.IsAsciiDigit(Current))
        {
            count = Number();
        }
        else if (char.IsAsciiLetter(Current))
        {
            return Name();
        }
        else
        {
            throw Unexpected();
        }

        if (AtEnd || Current != 'd')
        {
            return count;
        }

        _position++;
        var dice = new FormulaDice(count, Sides());
        if (!allowDice)
        {
            throw Fail(FormulaErrorKind.DicePlacement, text[start.._position], start);
        }

        if (count is FormulaNumber { Value: < 1 or > FormulaLimits.MaxDiceCount } literal)
        {
            throw Fail(FormulaErrorKind.DiceCount, literal.Value.ToString(CultureInfo.InvariantCulture), start);
        }

        return dice;
    }

    private FormulaNode Group()
    {
        Enter();
        _position++;
        var inner = Sum();
        Expect(')');
        _depth--;
        return inner;
    }
}
