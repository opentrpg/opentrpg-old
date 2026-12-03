using System.Text.RegularExpressions;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record ScaledTable<T>(IReadOnlyDictionary<int, T> Entries, string? Scale = null)
{
    public (int Key, T Value)? Lookup(int value)
    {
        var keys = Entries.Keys.Where(k => k <= value).ToList();
        return keys.Count == 0 ? null : (keys.Max(), Entries[keys.Max()]);
    }

    public (int Key, T Value, int Variable)? At(IFormulaVariables variables, string defaultScale)
    {
        var variable = ScaleVariables.Value(Scale ?? defaultScale, variables);
        return Lookup(variable) is { } entry ? (entry.Key, entry.Value, variable) : null;
    }

    public string Label(int variable, string defaultScale) => BreakdownLabels.TableBy(Scale ?? defaultScale, variable);

    public bool Equals(ScaledTable<T>? other) =>
        other is not null && Scale == other.Scale && Entries.OrderBy(e => e.Key).SequenceEqual(other.Entries.OrderBy(e => e.Key));

    public override int GetHashCode() => HashCode.Combine(Scale, Entries.Count);
}

public static partial class ScaleVariables
{
    public const string ClassLevel = "classLevel";
    public const string CharacterLevel = "level";
    public const string ProficiencyBonus = FormulaVocabulary.Proficiency;
    public const string ClassLevelPrefix = "classLevel:";
    public const string ScorePrefix = "score:";
    public const string ResourcePrefix = "resource:";
    public const string CounterPrefix = "counter:";
    public const int MaxLevelKey = 20;
    public const int MaxKey = 999;

    public static bool IsValid(string? scale) => scale switch
    {
        ClassLevel or CharacterLevel or ProficiencyBonus => true,
        { } s when s.StartsWith(ClassLevelPrefix, StringComparison.Ordinal) => KeyPattern().IsMatch(s[ClassLevelPrefix.Length..]),
        { } s when s.StartsWith(ScorePrefix, StringComparison.Ordinal) => Abilities.IsValid(s[ScorePrefix.Length..]),
        { } s when s.StartsWith(ResourcePrefix, StringComparison.Ordinal) => KeyPattern().IsMatch(s[ResourcePrefix.Length..]),
        { } s when s.StartsWith(CounterPrefix, StringComparison.Ordinal) => KeyPattern().IsMatch(s[CounterPrefix.Length..]),
        _ => false,
    };

    public static bool IsLevel(string? scale) =>
        scale is null or ClassLevel or CharacterLevel || scale.StartsWith(ClassLevelPrefix, StringComparison.Ordinal);

    public static (int Min, int Max) KeyRange(string? scale) => IsLevel(scale) ? (1, MaxLevelKey) : (0, MaxKey);

    public static int Value(string scale, IFormulaVariables variables)
    {
        ArgumentNullException.ThrowIfNull(variables);
        return variables.Value(FormulaScope.Unscoped, scale);
    }

    [GeneratedRegex("^[a-z0-9-]{1,100}$")]
    private static partial Regex KeyPattern();
}
