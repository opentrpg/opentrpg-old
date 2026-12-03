using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class SrdBeastCatalog(AppDbContext db, CatalogScopeContext scope) : IBeastCatalog
{
    internal static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    private List<BeastDto>? _all;

    public async Task<IReadOnlyList<BeastDto>> ListAsync(CancellationToken cancellationToken = default) =>
        (await AllAsync(cancellationToken)).Where(b => scope.Allows(b.Source)).ToList();

    public async Task<BeastDto?> FindAsync(string index, CancellationToken cancellationToken = default) =>
        (await AllAsync(cancellationToken)).FirstOrDefault(b => string.Equals(b.Index, index, StringComparison.OrdinalIgnoreCase));

    public static BeastDto? ToDto(CreatureDefinition row)
    {
        try
        {
            return JsonSerializer.Deserialize<BeastDto>(row.DataJson, JsonOptions) is { } beast
                ? beast with { Index = row.Index, Name = row.Name, Type = row.Type, Subtype = row.Subtype, Source = row.Source, Provenance = CatalogProvenance.Parse(row.ProvenanceJson) }
                : null;
        }
        catch (JsonException)
        {
            return null;
        }
    }

    public static CreatureDefinition ToRow(BeastDto beast, string source, string? provenanceJson) => new()
    {
        Index = beast.Index,
        Name = beast.Name,
        Type = beast.Type,
        Subtype = beast.Subtype,
        Size = beast.Size,
        ChallengeRating = beast.ChallengeRating,
        DataJson = JsonSerializer.Serialize(beast with { Source = source }, JsonOptions),
        Source = source,
        ProvenanceJson = provenanceJson,
    };

    private async Task<List<BeastDto>> AllAsync(CancellationToken cancellationToken)
    {
        if (_all is null)
        {
            var rows = await db.Set<CreatureDefinition>().AsNoTracking().ToListAsync(cancellationToken);
            _all = rows.Select(ToDto).OfType<BeastDto>().OrderBy(b => b.Name, StringComparer.OrdinalIgnoreCase).ToList();
        }

        return _all;
    }
}
