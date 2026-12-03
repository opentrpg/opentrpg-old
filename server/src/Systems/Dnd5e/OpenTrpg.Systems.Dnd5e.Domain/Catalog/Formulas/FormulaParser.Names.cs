using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

internal sealed partial class FormulaParser
{
    private FormulaNode Name()
    {
        var start = _position;
        var word = Word();
        if (FormulaLimits.Functions.Contains(word) && !AtEnd && Current == '(')
        {
            return Call(word, start);
        }

        var scope = FormulaScope.Unscoped;
        if (FormulaLimits.ScopeOf(word) is { } prefixed && !AtEnd && Current == ':')
        {
            scope = prefixed;
            _position++;
            word = Word();
        }

        var keyed = !AtEnd && Current == ':';
        var name = keyed ? $"{word}:{Argument(word, scope)}" : word;
        var source = text[start.._position];
        if (!vocabulary.HasScope(scope))
        {
            throw Fail(FormulaErrorKind.ScopeNotAllowed, source, start);
        }

        if (word.Length == 0 || !vocabulary.Knows(word) || (!AtEnd && Current == ':'))
        {
            throw Fail(FormulaErrorKind.UnknownName, source, start);
        }

        var known = keyed ? vocabulary.HasPrefix(scope, word) : vocabulary.Has(scope, word);
        if (!known)
        {
            throw Fail(vocabulary.HasPrefix(scope, word) || vocabulary.Has(scope, word) ? FormulaErrorKind.UnknownName : FormulaErrorKind.NameNotInScope, source, start);
        }

        Count();
        return new FormulaName(scope, name);
    }

    private string Argument(string word, FormulaScope scope)
    {
        _position++;
        var start = _position;
        var isAbility = word is FormulaVocabulary.Modifier or FormulaVocabulary.Score;
        if (word == FormulaVocabulary.Modifier && text.AsSpan(_position).StartsWith("max(", StringComparison.Ordinal))
        {
            return AbilityMax(start);
        }

        if (word == FormulaVocabulary.Modifier && !AtEnd && Current.ToString() == FormulaVocabulary.ChoiceMarker)
        {
            _position++;
            var choice = Key();
            return vocabulary.IsChoice(choice) ? FormulaVocabulary.ChoiceMarker + choice : throw Fail(FormulaErrorKind.UnknownChoice, choice, start);
        }

        var key = isAbility || word == FormulaVocabulary.Speed ? Word() : Key();
        if (isAbility && !Abilities.IsValid(key))
        {
            throw Fail(FormulaErrorKind.UnknownAbility, key, start);
        }

        return !vocabulary.HasPrefix(scope, word) || vocabulary.IsKey(scope, word, key)
            ? key
            : throw Fail(FormulaErrorKind.UnknownName, text[(start - word.Length - 1).._position], start);
    }

    private string AbilityMax(int start)
    {
        _position += "max(".Length;
        var abilities = new List<string>();
        do
        {
            if (abilities.Count > 0)
            {
                _position++;
            }

            var abilityStart = _position;
            var ability = Word();
            abilities.Add(Abilities.IsValid(ability) ? ability : throw Fail(FormulaErrorKind.UnknownAbility, ability, abilityStart));
        }
        while (!AtEnd && Current == ',');

        Expect(')');
        return abilities.Count >= 2
            ? $"max({string.Join(',', abilities)})"
            : throw Fail(FormulaErrorKind.MinMaxArguments, text[start.._position], start);
    }

    private FormulaCall Call(string function, int start)
    {
        Enter();
        _position++;
        var arguments = new List<FormulaNode> { Sum() };
        while (!AtEnd && Current == ',')
        {
            _position++;
            arguments.Add(Sum());
        }

        Expect(')');
        _depth--;
        var valid = function == "ceil"
            ? arguments is [FormulaBinary { Operator: '/' }]
            : arguments.Count >= 2;
        if (!valid)
        {
            throw Fail(function == "ceil" ? FormulaErrorKind.CeilArgument : FormulaErrorKind.MinMaxArguments, text[start.._position], start);
        }

        return new FormulaCall(function, arguments);
    }

    private string Word()
    {
        var start = _position;
        while (!AtEnd && char.IsAsciiLetter(Current))
        {
            _position++;
        }

        return text[start.._position];
    }

    private string Key()
    {
        var start = _position;
        while (!AtEnd && (char.IsAsciiLetterLower(Current) || char.IsAsciiDigit(Current) || Current == '-'))
        {
            _position++;
        }

        return text[start.._position];
    }
}
