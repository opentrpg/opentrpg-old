using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record CompanionVariables(IFormulaVariables Owner, CompanionBeast Self, string? Ability) : IFormulaVariables
{
    public IReadOnlyDictionary<string, int> AbilityBonuses { get; init; } = new Dictionary<string, int>();

    public int Score(string ability) => Self.Abilities.GetValueOrDefault(ability, 10) + AbilityBonuses.GetValueOrDefault(ability);

    public int Modifier(string ability) => Rules.AbilityRules.Modifier(Score(ability));

    public int Value(FormulaScope scope, string name)
    {
        var resolved = Resolve(name);
        return scope switch
        {
            FormulaScope.Owner => resolved.Length == 0 ? 0 : Owner.Value(FormulaScope.Unscoped, resolved),
            FormulaScope.Self => resolved.Length == 0 ? 0 : SelfValue(resolved),
            _ => throw new ArgumentOutOfRangeException(nameof(scope), scope, "Companion formulas use owner: and self:."),
        };
    }

    private string Resolve(string name)
    {
        var choice = $"{FormulaVocabulary.Modifier}:{FormulaVocabulary.ChoiceMarker}";
        return !name.StartsWith(choice, StringComparison.Ordinal) ? name
            : Ability is null ? string.Empty
            : $"{FormulaVocabulary.Modifier}:{Ability}";
    }

    private int SelfValue(string name) => name switch
    {
        "hp" => Self.HitPoints,
        "ac" => Self.ArmorClass,
        FormulaVocabulary.HitDie => Self.HitDie,
        "hitDice" => Self.HitDiceCount,
        FormulaVocabulary.Proficiency => Self.ProficiencyBonus,
        _ when name.StartsWith(FormulaVocabulary.Speed + ":", StringComparison.Ordinal) => Self.Speeds.GetValueOrDefault(name[(FormulaVocabulary.Speed.Length + 1)..]),
        _ when name.StartsWith(FormulaVocabulary.Modifier + ":", StringComparison.Ordinal) => Modifier(name[(FormulaVocabulary.Modifier.Length + 1)..]),
        _ when name.StartsWith(FormulaVocabulary.Score + ":", StringComparison.Ordinal) => Score(name[(FormulaVocabulary.Score.Length + 1)..]),
        _ => throw new ArgumentOutOfRangeException(nameof(name), name, "The creature does not provide this name."),
    };
}
