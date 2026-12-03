using System.Text.Json.Nodes;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Archive;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Core.Infrastructure.Resources;

namespace OpenTrpg.Core.Infrastructure.Archive;

public enum ArchiveColumnKind
{
    Campaign,

    Reference,

    UserRequired,

    UserOptional,

    Item,
}

public sealed record ArchiveColumn(string Property, ArchiveColumnKind Kind, string? Table = null, bool Required = false, bool DropRowIfMissing = false);

public sealed record ArchiveExportScope(AppDbContext Db, ArchiveRowCodec Codec, CampaignArchiveExportContext Context);

public sealed record ArchiveImportScope(ArchiveRowCodec Codec, CampaignArchiveImportContext Context);

public abstract class ArchiveTable
{
    public required string Name { get; init; }

    public string? Key { get; init; } = "Id";

    public string? KeyFrom { get; init; }

    public IReadOnlyList<ArchiveColumn> Columns { get; init; } = [];

    public IReadOnlyList<string> PlainGuids { get; init; } = [];

    public abstract Type EntityType { get; }

    public abstract Task<IReadOnlyList<object>> LoadAsync(AppDbContext db, Guid campaignId, CancellationToken cancellationToken = default);

    internal abstract Task<JsonArray> ExportAsync(ArchiveExportScope scope, CancellationToken cancellationToken);

    internal abstract void MapIds(JsonArray rows, CampaignArchiveImportContext context);

    internal abstract IReadOnlyList<object> Build(JsonArray rows, ArchiveImportScope scope, IReadOnlyDictionary<string, ItemTemplate> catalog);

    internal IReadOnlySet<string> Handled() => Columns.Select(c => c.Property).Concat(Key is null ? [] : [Key]).ToHashSet(StringComparer.Ordinal);
}

public sealed partial class ArchiveTable<T> : ArchiveTable
    where T : class
{
    public required Func<AppDbContext, Guid, IQueryable<T>> Query { get; init; }

    public Action<T, JsonObject, ArchiveExportScope>? OnExport { get; init; }

    public Func<T, JsonObject, ArchiveImportScope, bool>? OnImport { get; init; }

    public override Type EntityType => typeof(T);

    public override async Task<IReadOnlyList<object>> LoadAsync(AppDbContext db, Guid campaignId, CancellationToken cancellationToken = default) =>
        await Query(db, campaignId).AsNoTracking().ToListAsync(cancellationToken);

    internal override async Task<JsonArray> ExportAsync(ArchiveExportScope scope, CancellationToken cancellationToken)
    {
        var entities = await Query(scope.Db, scope.Context.CampaignId).AsNoTracking().ToListAsync(cancellationToken);
        var templates = await CatalogTemplatesAsync(scope.Db, entities, cancellationToken);
        var skip = Columns.Where(c => c.Kind is not ArchiveColumnKind.Reference and not ArchiveColumnKind.Item)
            .Select(c => c.Property)
            .ToHashSet(StringComparer.Ordinal);

        var rows = new JsonArray();
        foreach (var entity in entities)
        {
            var row = scope.Codec.Write(entity, skip);
            foreach (var column in Columns)
            {
                var value = scope.Codec.Get(entity, column.Property) as Guid?;
                switch (column.Kind)
                {
                    case ArchiveColumnKind.UserRequired or ArchiveColumnKind.UserOptional:
                        row[ArchiveRowCodec.JsonName(column.Property)] = scope.Context.UserRef(value);
                        break;
                    case ArchiveColumnKind.Item when value is { } id && templates.TryGetValue(id, out var template):
                        row["$template"] = new JsonObject { ["source"] = template.Source, ["index"] = template.Index, ["name"] = template.Name };
                        break;
                }
            }

            OnExport?.Invoke(entity, row, scope);
            rows.Add(row);
        }

        return rows;
    }

    internal override void MapIds(JsonArray rows, CampaignArchiveImportContext context)
    {
        if (Key is null || KeyFrom is not null)
        {
            return;
        }

        foreach (var row in Rows(rows))
        {
            context.MapNew(Name, ArchiveJson.Guid(row, ArchiveRowCodec.JsonName(Key)));
        }
    }

    private async Task<Dictionary<Guid, ItemTemplate>> CatalogTemplatesAsync(AppDbContext db, List<T> entities, CancellationToken cancellationToken)
    {
        var column = Columns.FirstOrDefault(c => c.Kind == ArchiveColumnKind.Item);
        if (column is null || entities.Count == 0)
        {
            return [];
        }

        var codec = new ArchiveRowCodec(db.Model);
        var ids = entities.Select(e => codec.Get(e, column.Property) as Guid?).OfType<Guid>().Distinct().ToList();
        var found = new Dictionary<Guid, ItemTemplate>();
        foreach (var chunk in ids.Chunk(500))
        {
            var list = chunk.ToList();
            foreach (var template in await db.ItemTemplates.AsNoTracking().Where(t => list.Contains(t.Id) && t.CampaignId == null).ToListAsync(cancellationToken))
            {
                found[template.Id] = template;
            }
        }

        return found;
    }
}
