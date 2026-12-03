using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record SheetVariables : IFormulaVariables
{
    public int ProficiencyBonus { get; init; }

    public int CharacterLevel { get; init; }

    public int OwnerLevel { get; init; }

    public IReadOnlyDictionary<string, int> ClassLevels { get; init; } = new Dictionary<string, int>();

    public Func<string, int> Modifier { get; init; } = _ => 0;

    public Func<string, int> Score { get; init; } = _ => 10;

    public Func<string, int> Resource { get; init; } = _ => 0;

    public Func<string, int> Counter { get; init; } = _ => 0;

    public int WalkingSpeed { get; init; }

    public SheetVariables ForClass(string? classIndex) =>
        this with { OwnerLevel = classIndex is null ? CharacterLevel : ClassLevels.GetValueOrDefault(classIndex) };

    public int Value(FormulaScope scope, string name) => name switch
    {
        FormulaVocabulary.Proficiency => ProficiencyBonus,
        ScaleVariables.CharacterLevel => CharacterLevel,
        FormulaVocabulary.ClassLevel => OwnerLevel,
        ModifierFormulas.WalkingSpeedName => WalkingSpeed,
        _ when name.StartsWith(ScaleVariables.ClassLevelPrefix, StringComparison.Ordinal) => ClassLevels.GetValueOrDefault(name[ScaleVariables.ClassLevelPrefix.Length..]),
        _ when name.StartsWith("mod:", StringComparison.Ordinal) => Modifier(name[4..]),
        _ when name.StartsWith("score:", StringComparison.Ordinal) => Score(name[6..]),
        _ when name.StartsWith(ScaleVariables.ResourcePrefix, StringComparison.Ordinal) => Resource(name[ScaleVariables.ResourcePrefix.Length..]),
        _ when name.StartsWith(ScaleVariables.CounterPrefix, StringComparison.Ordinal) => Counter(name[ScaleVariables.CounterPrefix.Length..]),
        _ => throw new ArgumentOutOfRangeException(nameof(name), name, "The sheet does not provide this name."),
    };

    public static SheetVariables Of(CharacterSheet sheet, Dnd5eCharacter character)
    {
        ArgumentNullException.ThrowIfNull(sheet);
        ArgumentNullException.ThrowIfNull(character);
        return new SheetVariables
        {
            ProficiencyBonus = sheet.ProficiencyBonus,
            CharacterLevel = Math.Max(1, sheet.TotalLevel),
            OwnerLevel = Math.Max(1, sheet.TotalLevel),
            ClassLevels = character.Classes.ToDictionary(c => c.ClassIndex, c => c.Level, StringComparer.Ordinal),
            Modifier = sheet.Modifier,
            Score = a => sheet.Abilities.TryGetValue(a, out var value) ? value.Score : 10,
            Resource = RemainingOf(character),
            Counter = character.CounterValue,
        };
    }

    public static SheetVariables OfSheet(CharacterSheet sheet)
    {
        ArgumentNullException.ThrowIfNull(sheet);
        return new SheetVariables
        {
            ProficiencyBonus = sheet.ProficiencyBonus,
            CharacterLevel = Math.Max(1, sheet.TotalLevel),
            OwnerLevel = Math.Max(1, sheet.TotalLevel),
            ClassLevels = sheet.HitDice.GroupBy(h => h.ClassIndex, StringComparer.Ordinal).ToDictionary(g => g.Key, g => g.First().Total, StringComparer.Ordinal),
            Modifier = sheet.Modifier,
            Score = a => sheet.Abilities.TryGetValue(a, out var value) ? value.Score : 10,
        };
    }

    public static SheetVariables FromCharacter(Dnd5eCharacter character)
    {
        ArgumentNullException.ThrowIfNull(character);
        var level = Math.Max(1, character.TotalLevel);
        var scores = character.BaseAbilities;
        return new SheetVariables
        {
            ProficiencyBonus = Rules.AbilityRules.ProficiencyBonus(level),
            CharacterLevel = level,
            OwnerLevel = level,
            ClassLevels = character.Classes.ToDictionary(c => c.ClassIndex, c => c.Level, StringComparer.Ordinal),
            Modifier = a => Rules.AbilityRules.Modifier(scores[a]),
            Score = a => scores[a],
            Resource = RemainingOf(character),
            Counter = character.CounterValue,
        };
    }

    public static Func<string, int> RemainingOf(Dnd5eCharacter character)
    {
        ArgumentNullException.ThrowIfNull(character);
        return key => character.Resources.FirstOrDefault(r => r.Key == key)?.Remaining ?? 0;
    }
}
