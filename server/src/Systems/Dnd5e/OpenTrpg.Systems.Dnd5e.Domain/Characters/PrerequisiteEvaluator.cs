using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record PrerequisiteFacts
{
    public required Dnd5eCharacter Character { get; init; }

    public required CharacterSheet Sheet { get; init; }

    public string? ClassIndex { get; init; }

    public int ClassLevel { get; init; }

    public int CharacterLevel { get; init; }

    public IReadOnlySet<string> Picks { get; init; } = new HashSet<string>(StringComparer.Ordinal);

    public IReadOnlySet<string> Pending { get; init; } = new HashSet<string>(StringComparer.Ordinal);

    public Func<string, int>? Score { get; init; }

    public string? Size { get; init; }

    public Func<string, bool> IsPactClass { get; init; } = classIndex => classIndex == "warlock";

    public Func<string, string> Name { get; init; } = index => index;

    public string? CurrentPactBoon { get; init; }

    public bool Detailed { get; init; }

    public int ScoreOf(string ability) => Score?.Invoke(ability) ?? Sheet.Abilities[ability].Score;
}

public sealed record PrerequisiteCheck(string Label, bool Met, string? Have);

public static partial class PrerequisiteEvaluator
{
    public static string? WhyNot(OptionPrerequisites prerequisites, PrerequisiteFacts facts)
    {
        var reasons = Reasons(prerequisites, facts);
        return reasons.Count == 0 ? null : string.Join(" ", reasons);
    }

    public static string? Text(OptionPrerequisites prerequisites, Func<string, string> name, string? classIndex = null)
    {
        ArgumentNullException.ThrowIfNull(prerequisites);
        if (prerequisites.IsEmpty)
        {
            return null;
        }

        var text = Describe(prerequisites, name, classIndex);
        return text.Length == 0 ? null : char.ToUpperInvariant(text[0]) + text[1..];
    }

    private static bool Knows(PrerequisiteFacts facts, string spell) =>
        facts.Character.Spells.Any(s => s.SpellIndex == spell) || facts.Pending.Contains(spell);

    private static bool HasSubclass(PrerequisiteFacts facts, string subclass) =>
        facts.Character.Classes.Any(c => c.SubclassIndex == subclass) || facts.Pending.Contains(subclass);

    private static bool HasClassFeature(OptionPrerequisites prerequisites, PrerequisiteFacts facts)
    {
        var classes = facts.Character.Classes.Select(c => c.ClassIndex)
            .Where(c => prerequisites.Classes.Count == 0 || prerequisites.Classes.Contains(c, StringComparer.Ordinal))
            .ToList();
        var casting = facts.Sheet.Spellcasting.Select(c => c.ClassIndex).ToHashSet(StringComparer.Ordinal);
        return prerequisites.ClassFeature switch
        {
            ClassFeatures.Spellcasting => classes.Any(c => casting.Contains(c) && !facts.IsPactClass(c)),
            ClassFeatures.PactMagic => classes.Any(c => casting.Contains(c) && facts.IsPactClass(c)),
            _ => classes.Count > 0,
        };
    }
}
