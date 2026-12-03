using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application;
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
}

public sealed record ListRollTablesQuery(string? Subclass = null, string? Class = null);

public sealed class ListRollTablesHandler(ICatalogRepository catalog)
{
    public async Task<IReadOnlyList<RollTableDto>> HandleAsync(ListRollTablesQuery query, CancellationToken cancellationToken = default)
    {
        var subclass = query.Subclass?.Trim();
        var classIndex = query.Class?.Trim();
        return (await catalog.ListRollTablesAsync(cancellationToken))
            .Where(t => string.IsNullOrEmpty(subclass) || t.SubclassIndex == subclass)
            .Where(t => string.IsNullOrEmpty(classIndex) || t.ClassIndex == classIndex)
            .Select(t => new RollTableDto(
                t.Key,
                t.Name,
                t.Dice,
                t.ClassIndex,
                t.SubclassIndex,
                t.Source,
                t.Entries.Select(e => new RollTableEntryDto(e.From, e.To, e.Text)).ToList())
            {
                Provenance = CatalogProvenance.Parse(t.ProvenanceJson),
            })
            .ToList();
    }
}
