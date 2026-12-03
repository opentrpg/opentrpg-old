using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdDataset
{
    private const int AllSkills = 18;

    private sealed class MultiClassingJson
    {
        public List<AbilityMinimumJson>? Prerequisites { get; set; }

        public AbilityOptionsJson? PrerequisiteOptions { get; set; }

        public List<ReferenceJson>? Proficiencies { get; set; }

        public List<MulticlassChoiceJson>? ProficiencyChoices { get; set; }
    }

    private sealed class AbilityMinimumJson
    {
        public ReferenceJson? AbilityScore { get; set; }

        public int? MinimumScore { get; set; }
    }

    private sealed class AbilityOptionsJson
    {
        public AbilityOptionsSourceJson? From { get; set; }
    }

    private sealed class AbilityOptionsSourceJson
    {
        public List<AbilityMinimumJson>? Options { get; set; }
    }

    private sealed class MulticlassChoiceJson
    {
        public int? Choose { get; set; }

        public string? Desc { get; set; }

        public ProficiencyChoiceSourceJson? From { get; set; }
    }

    private static string? Multiclassing(ClassJson c)
    {
        if (c.MultiClassing is not { } m)
        {
            throw new InvalidOperationException($"Class '{c.Index}': the dataset has no multi_classing.");
        }

        var prerequisites = (m.Prerequisites ?? []).ToDictionary(p => p.AbilityScore!.Index!, p => p.MinimumScore!.Value, StringComparer.Ordinal);
        var anyOf = (m.PrerequisiteOptions?.From?.Options ?? [])
            .Select(p => (IReadOnlyDictionary<string, int>)new Dictionary<string, int>(StringComparer.Ordinal) { [p.AbilityScore!.Index!] = p.MinimumScore!.Value })
            .ToList();
        var indexes = (m.Proficiencies ?? []).Select(p => p.Index!).ToList();
        var skills = (m.ProficiencyChoices ?? [])
            .Where(choice => choice.From?.Options?.All(o => o.Item?.Index?.StartsWith("skill-", StringComparison.Ordinal) == true) == true)
            .ToList();
        if (skills.Count > 1)
        {
            throw new InvalidOperationException($"Class '{c.Index}': more than one multiclass skill choice.");
        }

        var skill = skills.SingleOrDefault();
        return new ClassMulticlassing(
            prerequisites,
            indexes.Where(i => i.EndsWith("-armor", StringComparison.Ordinal) || i == "shields").ToList(),
            indexes.Where(i => !i.EndsWith("-armor", StringComparison.Ordinal) && i != "shields" && !i.EndsWith("-tools", StringComparison.Ordinal)).ToList(),
            indexes.Where(i => i.EndsWith("-tools", StringComparison.Ordinal)).ToList(),
            skill?.Choose ?? 0)
        {
            AnyOf = anyOf,
            SkillsFromAnySkill = skill?.From?.Options?.Count == AllSkills,
        }.ToJson();
    }
}
