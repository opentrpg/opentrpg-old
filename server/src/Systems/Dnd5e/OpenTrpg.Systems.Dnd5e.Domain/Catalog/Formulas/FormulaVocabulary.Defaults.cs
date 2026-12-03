using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

public sealed partial class FormulaVocabulary
{
    public const string Proficiency = "prof";
    public const string Modifier = "mod";
    public const string Score = "score";
    public const string Speed = "speed";
    public const string ClassLevel = "classLevel";
    public const string HalfClassLevel = "halfClassLevel";
    public const string HalfClassLevelUp = "halfClassLevelUp";
    public const string HitDie = "hitDie";
    public const string ModifierMax = "mod:max(";
    public const string ChoiceMarker = "$";

    public static IReadOnlyList<string> SpeedModes { get; } = ["walk", "swim", "fly", "climb", "burrow"];

    public static IReadOnlyList<string> CharacterNames { get; } =
        ["level", ClassLevel, HalfClassLevel, HalfClassLevelUp, "spellAttack", "spellDc", "ac", "hpMax"];

    public static IReadOnlyList<string> CreatureNames { get; } = ["hp", HitDie, "hitDice", "ac"];

    public static FormulaVocabulary Character => Empty.WithCharacter(FormulaScope.Unscoped);

    public static FormulaVocabulary Companion => Empty.WithCharacter(FormulaScope.Owner).WithCreature(FormulaScope.Self);

    public static FormulaVocabulary Pilot => Empty.WithAbilities(FormulaScope.Pilot)
        .WithNames(FormulaScope.Pilot, "attacksPerAction")
        .WithCreature(FormulaScope.Self);

    public FormulaVocabulary WithAbilities(FormulaScope scope) =>
        WithNames(scope, Proficiency)
            .WithKeyed(scope, Modifier, Abilities.IsValid)
            .WithKeyed(scope, Score, Abilities.IsValid);

    public FormulaVocabulary WithCharacter(FormulaScope scope) =>
        WithAbilities(scope).WithNames(scope, [.. CharacterNames]);

    public FormulaVocabulary WithCreature(FormulaScope scope) =>
        WithAbilities(scope).WithNames(scope, [.. CreatureNames]).WithKeyed(scope, Speed, SpeedModes.Contains);
}
