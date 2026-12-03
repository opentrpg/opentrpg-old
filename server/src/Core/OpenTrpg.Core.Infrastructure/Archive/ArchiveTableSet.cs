using System.Text.Json.Nodes;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Archive;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Core.Infrastructure.Resources;

namespace OpenTrpg.Core.Infrastructure.Archive;

public static class ArchiveTableSet
{
    public static async Task<JsonObject> ExportAsync(IReadOnlyList<ArchiveTable> tables, ArchiveExportScope scope, CancellationToken cancellationToken)
    {
        var result = new JsonObject();
        foreach (var table in tables)
        {
            result[table.Name] = await table.ExportAsync(scope, cancellationToken);
        }

        return result;
    }

    public static async Task<IReadOnlyList<object>> BuildAsync(
        IReadOnlyList<ArchiveTable> tables, JsonObject source, AppDbContext db, CampaignArchiveImportContext context, CancellationToken cancellationToken)
    {
        var rows = new Dictionary<string, JsonArray>(StringComparer.Ordinal);
        foreach (var table in tables)
        {
            rows[table.Name] = source[table.Name] switch
            {
                null => [],
                JsonArray array => array,
                _ => throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveTableNotList, table.Name)),
            };
            table.MapIds(rows[table.Name], context);
        }

        var catalog = await CatalogByIndexAsync(db, rows.Values, cancellationToken);
        var scope = new ArchiveImportScope(new ArchiveRowCodec(db.Model), context);
        var built = new List<object>();
        foreach (var table in tables)
        {
            built.AddRange(table.Build(rows[table.Name], scope, catalog));
        }

        return built;
    }

    private static async Task<IReadOnlyDictionary<string, ItemTemplate>> CatalogByIndexAsync(AppDbContext db, IEnumerable<JsonArray> tables, CancellationToken cancellationToken)
    {
        var indexes = tables.SelectMany(t => t)
            .Select(r => (r as JsonObject)?["$template"] as JsonObject)
            .Select(t => t?["index"] is JsonValue v && v.TryGetValue<string>(out var index) && index.Length <= 200 ? index : null)
            .OfType<string>()
            .Distinct(StringComparer.Ordinal)
            .ToList();
        var found = new Dictionary<string, ItemTemplate>(StringComparer.Ordinal);
        foreach (var chunk in indexes.Chunk(500))
        {
            var list = chunk.ToList();
            foreach (var template in await db.ItemTemplates.AsNoTracking().Where(t => t.CampaignId == null && t.Index != null && list.Contains(t.Index)).ToListAsync(cancellationToken))
            {
                found[template.Index!] = template;
            }
        }

        return found;
    }
}
