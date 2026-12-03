using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Catalog.Formulas;

public sealed class FakeFormulaVariables : IFormulaVariables
{
    private readonly Dictionary<(FormulaScope, string), int> _values = new()
    {
        [(FormulaScope.Unscoped, "prof")] = 3,
        [(FormulaScope.Unscoped, "level")] = 7,
        [(FormulaScope.Unscoped, "classLevel")] = 5,
        [(FormulaScope.Unscoped, "mod:str")] = 1,
        [(FormulaScope.Unscoped, "mod:dex")] = 3,
        [(FormulaScope.Unscoped, "mod:wis")] = 2,
        [(FormulaScope.Unscoped, "score:wis")] = 14,
        [(FormulaScope.Unscoped, "spellAttack")] = 6,
        [(FormulaScope.Unscoped, "spellDc")] = 14,
        [(FormulaScope.Unscoped, "ac")] = 16,
        [(FormulaScope.Unscoped, "hpMax")] = 52,
        [(FormulaScope.Unscoped, "mod:$lanza-bruma")] = 4,
        [(FormulaScope.Unscoped, "resource:chispas-ejemplo")] = 5,
        [(FormulaScope.Owner, "prof")] = 2,
        [(FormulaScope.Owner, "level")] = 4,
        [(FormulaScope.Owner, "classLevel")] = 4,
        [(FormulaScope.Owner, "mod:wis")] = 3,
        [(FormulaScope.Owner, "mod:$lanza-bruma")] = 1,
        [(FormulaScope.Self, "hp")] = 11,
        [(FormulaScope.Self, "hitDie")] = 8,
        [(FormulaScope.Self, "hitDice")] = 2,
        [(FormulaScope.Self, "ac")] = 13,
        [(FormulaScope.Self, "speed:fly")] = 60,
        [(FormulaScope.Self, "mod:con")] = 1,
        [(FormulaScope.Pilot, "prof")] = 4,
        [(FormulaScope.Pilot, "mod:str")] = 3,
        [(FormulaScope.Pilot, "attacksPerAction")] = 2,
    };

    public int Value(FormulaScope scope, string name) => _values[(scope, name)];

    public static FormulaValue Evaluate(string text, FormulaVocabulary vocabulary) =>
        Formula.Require(text, vocabulary).Evaluate(new FakeFormulaVariables());
}
