using System.Globalization;

namespace OpenTrpg.Tools.SrdPack;

internal sealed record SubclassSpell(int Level, string Spell);

internal static partial class SrdDataset
{
    private static readonly HashSet<string> AlwaysPreparedSubclassSpells = new(StringComparer.Ordinal) { "cleric", "druid", "paladin" };

    private static readonly Lazy<IReadOnlyDictionary<string, IReadOnlyList<SubclassSpell>>> SubclassSpellsCache =
        new(() => Read<SubclassSpellsJson>("Subclasses").Where(s => AlwaysPreparedSubclassSpells.Contains(s.Class?.Index ?? string.Empty)).ToDictionary(
            s => s.Index,
            s => (IReadOnlyList<SubclassSpell>)(s.Spells ?? [])
                .Where(e => e.Prerequisites is { Count: > 0 } p && p.All(r => r.Type == "level"))
                .Select(e => new SubclassSpell(LevelOf(e.Prerequisites!), e.Spell?.Index ?? throw new InvalidOperationException($"Subclass '{s.Index}': a spell without index.")))
                .OrderBy(e => e.Level)
                .ToList(),
            StringComparer.Ordinal));

    public static IReadOnlyDictionary<string, IReadOnlyList<SubclassSpell>> SubclassSpells => SubclassSpellsCache.Value;

    private static int LevelOf(List<SubclassSpellPrerequisiteJson> prerequisites)
    {
        var index = prerequisites.Single().Index ?? string.Empty;
        return int.TryParse(index[(index.LastIndexOf('-') + 1)..], NumberStyles.None, CultureInfo.InvariantCulture, out var level)
            ? level
            : throw new InvalidOperationException($"Subclass spell prerequisite '{index}' is not a class level.");
    }

    private sealed class SubclassSpellsJson
    {
        public string Index { get; set; } = string.Empty;

        public ReferenceJson? Class { get; set; }

        public List<SubclassSpellJson>? Spells { get; set; }
    }

    private sealed class SubclassSpellJson
    {
        public List<SubclassSpellPrerequisiteJson>? Prerequisites { get; set; }

        public ReferenceJson? Spell { get; set; }
    }

    private sealed class SubclassSpellPrerequisiteJson
    {
        public string? Index { get; set; }

        public string? Type { get; set; }
    }
}
