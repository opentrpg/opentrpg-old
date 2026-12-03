using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record RollTableEntryDto(int From, int To, string Text);

public sealed record RollTableDto(
    string Key,
    string Name,
    string Dice,
    string? ClassIndex,
    string? SubclassIndex,
    string Source,
    IReadOnlyList<RollTableEntryDto> Entries)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }
}

public sealed record ListRollTablesQuery(string? Subclass = null, string? Class = null);

public sealed class ListRollTablesHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<IReadOnlyList<RollTableDto>> HandleAsync(ListRollTablesQuery query, CancellationToken cancellationToken = default)
    {
        var subclass = query.Subclass?.Trim();
        var classIndex = query.Class?.Trim();
        var resolved = await texts.GetAsync(cancellationToken);
        return (await catalog.ListRollTablesAsync(cancellationToken))
            .Where(t => string.IsNullOrEmpty(subclass) || t.SubclassIndex == subclass)
            .Where(t => string.IsNullOrEmpty(classIndex) || t.ClassIndex == classIndex)
            .Select(t => Table(t, resolved.For(t.Source, t.LocalizedJson), resolved))
            .ToList();
    }

    private static RollTableDto Table(Domain.Catalog.RollTable t, TextResolution texts, ContentTexts resolved) =>
        new(
            t.Key, texts.Text("name", t.Name), t.Dice, t.ClassIndex, t.SubclassIndex, t.Source,
            [.. t.Entries.Select(e => new RollTableEntryDto(e.From, e.To, resolved.For(t.Source, e.Localized).Text("text", e.Text)))])
        {
            Provenance = CatalogProvenance.Parse(t.ProvenanceJson),
            Language = texts.Language,
            Original = texts.Original,
        };
}
