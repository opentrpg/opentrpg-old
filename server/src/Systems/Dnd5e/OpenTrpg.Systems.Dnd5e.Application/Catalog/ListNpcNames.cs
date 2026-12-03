using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record NpcNameTableDto(
    string Index,
    IReadOnlyList<string> Races,
    IReadOnlyList<string> Starts,
    IReadOnlyList<string> Middles,
    IReadOnlyList<string> Ends,
    IReadOnlyList<string> Families,
    string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public static NpcNameTableDto From(NpcNameTable table)
    {
        ArgumentNullException.ThrowIfNull(table);
        return new(table.Index, table.Races, table.Starts, table.Middles, table.Ends, table.Families, table.Source)
        {
            Provenance = CatalogProvenance.Parse(table.ProvenanceJson),
        };
    }
}

public sealed class ListNpcNamesHandler(ICatalogRepository catalog)
{
    public async Task<IReadOnlyList<NpcNameTableDto>> HandleAsync(CancellationToken cancellationToken = default) =>
        (await catalog.ListNpcNameTablesAsync(cancellationToken)).Select(NpcNameTableDto.From).ToList();
}
