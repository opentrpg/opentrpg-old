using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record OptionDetailDto(
    string Index,
    string Name,
    string SetId,
    string SetName,
    IReadOnlyList<string> Description,
    string? PrerequisitesText,
    string? Trigger,
    string? Category,
    bool Repeatable,
    string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public string? Sound { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static OptionDetailDto From(OptionDefinition o, string setName, ContentTexts texts)
    {
        var t = texts.For(o.Source, o.LocalizedJson);
        return new(
            o.Index, t.Text("name", o.Name), o.SetId, setName, t.Paragraphs("description", o.Description), t.NullableText("prerequisitesText", o.PrerequisitesText),
            ElementConditions.Trigger(t.NullableText("trigger", o.Trigger)), o.Category, o.Repeatable, o.Source)
        {
            Provenance = CatalogProvenance.Parse(o.ProvenanceJson),
            Sound = o.Sound,
            Language = t.Language,
            Original = t.Original,
        };
    }
}

public sealed class GetOptionHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<OptionDetailDto> HandleAsync(string index, CancellationToken cancellationToken = default)
    {
        var option = await catalog.GetOptionAsync(index, cancellationToken) ?? throw CatalogErrors.OptionNotFound();
        var set = (await catalog.ListOptionSetsAsync([option.SetId], cancellationToken)).FirstOrDefault();
        var resolved = await texts.GetAsync(cancellationToken);
        var setName = set is null ? option.SetId : resolved.Name(set.Source, set.LocalizedJson, set.Name);
        return OptionDetailDto.From(option, setName, resolved);
    }
}
