using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;


namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record SpellSummaryDto(
    string Index,
    string Name,
    int Level,
    string School,
    string CastingTime,
    string Range,
    IReadOnlyList<string> Components,
    string Duration,
    bool Concentration,
    bool Ritual,
    IReadOnlyList<string> ClassIndexes,
    string Source,
    string Category,
    IReadOnlyList<SpellExpansionDto> ExpandedBy)
{
    public CatalogProvenance? Provenance { get; init; }

    public IReadOnlyList<string> Tags { get; init; } = [];

    public string? Trigger { get; init; }

    public string? Sound { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static SpellSummaryDto From(SpellDefinition s, ContentTexts texts, IReadOnlyList<SpellExpansionDto>? expandedBy = null)
    {
        var t = texts.For(s.Source, s.LocalizedJson);
        return new(
            s.Index, t.Text("name", s.Name), s.Level, s.School, s.CastingTime, s.Range, s.Components, s.Duration, s.IsConcentration, s.IsRitual, s.ClassIndexes,
            s.Source, s.Category.ToString(), expandedBy ?? [])
        {
            Tags = s.Tags,
            Trigger = ElementConditions.Trigger(t.NullableText("trigger", s.Trigger)),
            Sound = s.Sound,
            Provenance = CatalogProvenance.Parse(s.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
}

public sealed record SpellExpansionDto(string SubclassIndex, string SubclassName, string ClassIndex, string Source)
{
    public static ILookup<string, SpellExpansionDto> Lookup(IEnumerable<SubclassDefinition> subclasses, ContentTexts texts, IEnumerable<SpellDefinition>? spells = null)
    {
        var list = subclasses.ToList();
        var tagged = (spells ?? []).Where(s => s.Tags.Count > 0).ToList();
        return list
            .SelectMany(sc => sc.ExpandedSpellList.Select(e => e.Index)
                .Concat(sc.ExpandedSpellTags.Count == 0 ? [] : tagged.Where(sc.Expands).Select(s => s.Index))
                .Distinct(StringComparer.Ordinal)
                .Select(index => (Index: index, Dto: new SpellExpansionDto(sc.Index, texts.Name(sc.Source, sc.LocalizedJson, sc.Name), sc.ClassIndex, sc.Source))))
            .ToLookup(x => x.Index, x => x.Dto, StringComparer.Ordinal);
    }
}

public sealed record SpellDamageDto(
    string? Dice,
    string? Type,
    IReadOnlyDictionary<int, string>? AtSlotLevel,
    IReadOnlyDictionary<int, string>? AtCharacterLevel);

public sealed record SpellDetailDto(
    string Index,
    string Name,
    int Level,
    string School,
    string CastingTime,
    string Range,
    IReadOnlyList<string> Components,
    string? Material,
    string Duration,
    bool Concentration,
    bool Ritual,
    IReadOnlyList<string> Description,
    IReadOnlyList<string> HigherLevel,
    IReadOnlyList<string> ClassIndexes,
    IReadOnlyList<string> SubclassIndexes,
    string? AttackType,
    SpellDamageDto? Damage,
    IReadOnlyDictionary<int, string>? HealAtSlotLevel,
    string? DcAbility,
    string Source,
    string Category,
    IReadOnlyList<SpellExpansionDto> ExpandedBy)
{
    public CatalogProvenance? Provenance { get; init; }

    public IReadOnlyList<string> RitualForClasses { get; init; } = [];

    public IReadOnlyList<string> Tags { get; init; } = [];

    public string? Trigger { get; init; }

    public string? Sound { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }
}
