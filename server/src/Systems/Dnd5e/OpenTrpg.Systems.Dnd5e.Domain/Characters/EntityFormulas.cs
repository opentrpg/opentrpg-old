using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record EntityVariables(
    int ProficiencyBonus,
    int ClassLevel,
    int CharacterLevel,
    IReadOnlyDictionary<string, int> Modifiers,
    IReadOnlyDictionary<string, int> Scores) : IFormulaVariables
{
    public int ArmorClass { get; init; }

    public int HitPointsMax { get; init; }

    public IReadOnlyDictionary<string, int> Speeds { get; init; } = new Dictionary<string, int>();

    public IReadOnlyDictionary<string, int> SelfScores { get; init; } = new Dictionary<string, int>();

    public int? Die { get; init; }

    public int AttacksPerAction { get; init; } = 1;

    public EntityVariables? Pilot { get; init; }

    public EntityVariables PilotOrOwner => Pilot ?? this;

    public int Value(FormulaScope scope, string name) => scope switch
    {
        FormulaScope.Unscoped when name == EntityFormulas.Die => Die ?? 0,
        FormulaScope.Owner => Character(name),
        FormulaScope.Pilot => PilotOrOwner.Character(name),
        FormulaScope.Self => Self(name),
        _ => throw new ArgumentOutOfRangeException(nameof(name), name, null),
    };

    private int Character(string name) => name switch
    {
        FormulaVocabulary.Proficiency => ProficiencyBonus,
        "level" => CharacterLevel,
        FormulaVocabulary.ClassLevel => ClassLevel,
        "ac" => ArmorClass,
        "hpMax" => HitPointsMax,
        "spellAttack" or "spellDc" => 0,
        "attacksPerAction" => AttacksPerAction,
        _ => Ability(name),
    };

    private int Self(string name) => name switch
    {
        "hp" or "ac" or FormulaVocabulary.HitDie or "hitDice" => 0,
        _ when name.StartsWith(FormulaVocabulary.Speed + ":", StringComparison.Ordinal) => Speeds.GetValueOrDefault(name[(FormulaVocabulary.Speed.Length + 1)..]),
        _ when name.StartsWith(FormulaVocabulary.Modifier + ":", StringComparison.Ordinal) => Rules.AbilityRules.Modifier(SelfScores.GetValueOrDefault(name[(FormulaVocabulary.Modifier.Length + 1)..], 10)),
        _ when name.StartsWith(FormulaVocabulary.Score + ":", StringComparison.Ordinal) => SelfScores.GetValueOrDefault(name[(FormulaVocabulary.Score.Length + 1)..], 10),
        _ => throw new ArgumentOutOfRangeException(nameof(name), name, null),
    };

    private int Ability(string name) =>
        name.StartsWith(FormulaVocabulary.Modifier + ":", StringComparison.Ordinal) ? Modifiers.GetValueOrDefault(name[(FormulaVocabulary.Modifier.Length + 1)..])
        : name.StartsWith(FormulaVocabulary.Score + ":", StringComparison.Ordinal) ? Scores.GetValueOrDefault(name[(FormulaVocabulary.Score.Length + 1)..])
        : throw new ArgumentOutOfRangeException(nameof(name), name, null);
}

public static class EntityFormulas
{
    public const string Die = "die";

    public static FormulaVocabulary Vocabulary { get; } = FormulaVocabulary.Pilot.WithCharacter(FormulaScope.Owner);

    public static FormulaVocabulary RepairVocabulary { get; } = Vocabulary.WithNames(FormulaScope.Unscoped, Die);

    public static int? Evaluate(string? text, FormulaVocabulary vocabulary, IFormulaVariables variables) =>
        string.IsNullOrWhiteSpace(text) || Formula.Parse(text, vocabulary).Formula is not { } formula
            ? null
            : formula.Evaluate(variables) is { IsFixed: true } value ? value.Min : null;
}
