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

    public static SpellSummaryDto From(SpellDefinition s, IReadOnlyList<SpellExpansionDto>? expandedBy = null) => new(
        s.Index, s.Name, s.Level, s.School, s.CastingTime, s.Range, s.Components, s.Duration, s.IsConcentration, s.IsRitual, s.ClassIndexes, s.Source, s.Category.ToString(), expandedBy ?? [])
    {
        Tags = s.Tags,
        Trigger = ElementConditions.Trigger(s.Trigger),
        Provenance = CatalogProvenance.Parse(s.ProvenanceJson),
    };
}

public sealed record SpellExpansionDto(string SubclassIndex, string SubclassName, string ClassIndex, string Source)
{
    public static ILookup<string, SpellExpansionDto> Lookup(IEnumerable<SubclassDefinition> subclasses, IEnumerable<SpellDefinition>? spells = null)
    {
        var list = subclasses.ToList();
        var tagged = (spells ?? []).Where(s => s.Tags.Count > 0).ToList();
        return list
            .SelectMany(sc => sc.ExpandedSpellList.Select(e => e.Index)
                .Concat(sc.ExpandedSpellTags.Count == 0 ? [] : tagged.Where(sc.Expands).Select(s => s.Index))
                .Distinct(StringComparer.Ordinal)
                .Select(index => (Index: index, Dto: new SpellExpansionDto(sc.Index, sc.Name, sc.ClassIndex, sc.Source))))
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
}

public sealed record ConditionDto(string Index, string Name, IReadOnlyList<string> Description)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public IReadOnlyDictionary<string, string>? LocalizedNames { get; init; }

    public static ConditionDto From(ConditionDefinition c) => new(c.Index, c.Name, c.Description)
    {
        Source = c.Source,
        LocalizedNames = CatalogLocalizedNames.Parse(c.LocalizedNamesJson),
        Provenance = CatalogProvenance.Parse(c.ProvenanceJson),
    };
}

public sealed record RuleSummaryDto(string Index, string Title, string Category, IReadOnlyList<string> Tags, string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public static RuleSummaryDto From(RuleDefinition r) => new(r.Index, r.Title, r.Category, r.Tags, r.Source)
    {
        Provenance = CatalogProvenance.Parse(r.ProvenanceJson),
    };
}

public sealed record RuleDto(string Index, string Title, string Category, IReadOnlyList<string> Body, IReadOnlyList<string> Tags, string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public static RuleDto From(RuleDefinition r) => new(r.Index, r.Title, r.Category, r.Body, r.Tags, r.Source)
    {
        Provenance = CatalogProvenance.Parse(r.ProvenanceJson),
    };
}

public sealed record ReferenceEntryDto(string Kind, string Index, string Name, IReadOnlyList<string> Description, string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public static ReferenceEntryDto From(ReferenceEntry e) => new(e.Kind, e.Index, e.Name, CatalogJson.StringList(e.DescriptionJson), e.Source)
    {
        Provenance = CatalogProvenance.Parse(e.ProvenanceJson),
    };
}

public sealed record SkillDto(string Index, string Name, string AbilityIndex, IReadOnlyList<string> Description)
{
    public static SkillDto From(SkillDefinition s) => new(s.Index, s.Name, s.AbilityIndex, s.Description);
}
