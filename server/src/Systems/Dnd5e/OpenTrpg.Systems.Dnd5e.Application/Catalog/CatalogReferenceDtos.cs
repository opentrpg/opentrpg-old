using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record ConditionDto(string Index, string Name, IReadOnlyList<string> Description)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static ConditionDto From(ConditionDefinition c, ContentTexts texts)
    {
        var t = texts.For(c.Source, c.LocalizedJson);
        return new(c.Index, t.Text("name", c.Name), t.Paragraphs("description", c.Description))
        {
            Source = c.Source,
            Provenance = CatalogProvenance.Parse(c.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
}

public sealed record RuleSummaryDto(string Index, string Title, string Category, IReadOnlyList<string> Tags, string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static RuleSummaryDto From(RuleDefinition r, ContentTexts texts)
    {
        var t = texts.For(r.Source, r.LocalizedJson);
        return new(r.Index, t.Text("title", r.Title), r.Category, t.Labels("tags", r.Tags), r.Source)
        {
            Provenance = CatalogProvenance.Parse(r.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
}

public sealed record RuleDto(string Index, string Title, string Category, IReadOnlyList<string> Body, IReadOnlyList<string> Tags, string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static RuleDto From(RuleDefinition r, ContentTexts texts)
    {
        var t = texts.For(r.Source, r.LocalizedJson);
        return new(r.Index, t.Text("title", r.Title), r.Category, t.Paragraphs("body", r.Body), t.Labels("tags", r.Tags), r.Source)
        {
            Provenance = CatalogProvenance.Parse(r.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
}

public sealed record ReferenceEntryDto(string Kind, string Index, string Name, IReadOnlyList<string> Description, string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static ReferenceEntryDto From(ReferenceEntry e, ContentTexts texts)
    {
        var t = texts.For(e.Source, e.LocalizedJson);
        return new(e.Kind, e.Index, t.Text("name", e.Name), t.Paragraphs("description", CatalogJson.StringList(e.DescriptionJson)), e.Source)
        {
            Provenance = CatalogProvenance.Parse(e.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
}

public sealed record SkillDto(string Index, string Name, string AbilityIndex, IReadOnlyList<string> Description)
{
    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static SkillDto From(SkillDefinition s, ContentTexts texts)
    {
        var t = texts.For(Dnd5eCatalogSources.Srd, s.LocalizedJson);
        return new(s.Index, t.Text("name", s.Name), s.AbilityIndex, t.Paragraphs("description", s.Description))
        {
            Language = t.Language,
            Original = t.Original,
        };
    }
}
