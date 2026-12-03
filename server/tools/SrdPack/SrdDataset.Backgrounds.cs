using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdDataset
{
    private static BackgroundDefinition MapBackground(BackgroundJson b, IReadOnlyDictionary<string, IReadOnlyList<StartingItem>> contents) => new()
    {
        Index = b.Index,
        Name = b.Name ?? b.Index,
        FeatureName = b.Feature?.Name ?? string.Empty,
        FeatureDescription = b.Feature?.Desc ?? [],
        StartingEquipmentText = StartingEquipment(b.StartingEquipment, b.StartingEquipmentOptions, b.StartingGold),
        StartingEquipmentJson = StructuredStartingEquipment(
            b.StartingEquipment, b.StartingEquipmentOptions, null, ToCopper(b.StartingGold?.Quantity, b.StartingGold?.Unit), contents).ToJson(),
        ChoicesJson = OriginChoices(null, b.LanguageOptions, b.StartingProficiencyOptions, [], new Dictionary<string, TraitJson>(), FixedSkills(b)).ToJson(),
        PersonalityJson = Personality(b)?.ToJson(),
    };

    private static List<OriginOption> FixedSkills(BackgroundJson b) =>
        (b.StartingProficiencies ?? [])
            .Where(p => p.Index?.StartsWith("skill-", StringComparison.Ordinal) == true)
            .Select(p => new OriginOption(p.Index!["skill-".Length..], StripPrefix(p.Name ?? p.Index!, "Skill: ")))
            .ToList();

    private static BackgroundPersonality? Personality(BackgroundJson b)
    {
        static List<BackgroundTableEntry> Strings(PersonalityOptionSetJson? set) =>
            (set?.From?.Options ?? [])
                .Select(o => (o.String ?? o.Desc)?.Trim())
                .Where(t => !string.IsNullOrEmpty(t))
                .Select(t => BackgroundTableEntry.Plain(t!))
                .ToList();

        static BackgroundTableEntry Ideal(string text, string? alignment) => alignment is null
            ? BackgroundTableEntry.Plain(text)
            : new BackgroundTableEntry(text, new Dictionary<string, string>(StringComparer.Ordinal) { [BackgroundTableEntry.AlignmentTag] = alignment });

        var ideals = (b.Ideals?.From?.Options ?? [])
            .Where(o => !string.IsNullOrWhiteSpace(o.Desc ?? o.String))
            .Select(o => Ideal((o.Desc ?? o.String)!.Trim(), IdealAlignment(o.Alignments)))
            .ToList();
        var personality = new BackgroundPersonality(Strings(b.PersonalityTraits), ideals, Strings(b.Bonds), Strings(b.Flaws));
        return personality.IsEmpty ? null : personality;
    }

    private static readonly string[] AllAlignments =
    [
        "lawful-good", "neutral-good", "chaotic-good", "lawful-neutral", "neutral", "chaotic-neutral", "lawful-evil", "neutral-evil", "chaotic-evil",
    ];

    private static string? IdealAlignment(IReadOnlyCollection<ReferenceJson>? alignments)
    {
        var indexes = (alignments ?? []).Select(a => a.Index).Where(i => !string.IsNullOrEmpty(i)).Select(i => i!).Distinct().ToList();
        if (indexes.Count == 0)
        {
            return null;
        }

        if (AllAlignments.All(indexes.Contains))
        {
            return "Any";
        }

        static string Part(string index, int part) => index == "neutral" ? "neutral" : index.Split('-')[part];
        if (indexes.Count == 3)
        {
            foreach (var part in new[] { 0, 1 })
            {
                var axis = Part(indexes[0], part);
                if (indexes.All(i => Part(i, part) == axis))
                {
                    return char.ToUpperInvariant(axis[0]) + axis[1..];
                }
            }
        }

        var names = (alignments ?? []).Where(a => !string.IsNullOrEmpty(a.Name)).Select(a => a.Name!).Distinct().ToList();
        return names.Count == 0 ? null : string.Join(", ", names);
    }

    private static ConditionDefinition MapCondition(ConditionJson c) => new()
    {
        Index = c.Index,
        Name = c.Name ?? c.Index,
        Description = c.Desc ?? [],
    };

    private static ConditionDefinition Concentration { get; } = new()
    {
        Index = "concentration",
        Name = "Concentration",
        Description =
        [
            "Some spells require you to maintain concentration in order to keep their magic active. If you lose concentration, such a spell ends.",
            "If a spell must be maintained with concentration, that fact appears in its Duration entry, and the spell specifies how long you can concentrate on it. You can end concentration at any time (no action required).",
            "Normal activity, such as moving and attacking, doesn't interfere with concentration. The following factors can break concentration:",
            "- Casting another spell that requires concentration. You lose concentration on a spell if you cast another spell that requires concentration. You can't concentrate on two spells at once.",
            "- Taking damage. Whenever you take damage while you are concentrating on a spell, you must make a Constitution saving throw to maintain your concentration. The DC equals 10 or half the damage you take, whichever number is higher. If you take damage from multiple sources, such as an arrow and a dragon's breath, you make a separate saving throw for each source of damage.",
            "- Being incapacitated or killed. You lose concentration on a spell if you are incapacitated or if you die.",
            "The GM might also decide that certain environmental phenomena, such as a wave crashing over you while you're on a storm-tossed ship, require you to succeed on a DC 10 Constitution saving throw to maintain concentration on a spell.",
        ],
    };

    private static SkillDefinition MapSkill(SkillJson s) => new()
    {
        Index = s.Index,
        Name = s.Name ?? s.Index,
        AbilityIndex = s.AbilityScore?.Index ?? string.Empty,
        Description = s.Desc ?? [],
    };

    private static EquipmentCategory MapEquipmentCategory(EquipmentCategoryJson c) => new()
    {
        Index = c.Index,
        Name = c.Name ?? c.Index,
        ItemIndexes = Indexes(c.Equipment).Distinct(StringComparer.Ordinal).ToList(),
    };
}
