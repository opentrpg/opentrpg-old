using System.Text.Json.Nodes;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Archive;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Infrastructure.Persistence;

namespace OpenTrpg.Core.Infrastructure.Archive;

/// <summary>What a column of an archived table refers to, so the import can rewrite it.</summary>
public enum ArchiveColumnKind
{
    /// <summary>The campaign: omitted from the row; the new campaign on import.</summary>
    Campaign,

    /// <summary>A row of another archived table (<see cref="ArchiveColumn.Table"/>), rewritten with the id map.</summary>
    Reference,

    /// <summary>A required user: an export id in the archive; the importer on import.</summary>
    UserRequired,

    /// <summary>An optional user: an export id in the archive; null on import.</summary>
    UserOptional,

    /// <summary>An item template: a homebrew one of the archive, or a catalog one found again by source and index.</summary>
    Item,
}

/// <param name="Property">CLR name of the property.</param>
/// <param name="Table">Archived table of a <see cref="ArchiveColumnKind.Reference"/>.</param>
/// <param name="Required">A reference that must resolve (a dangling one is an invalid archive).</param>
/// <param name="DropRowIfMissing">The row is left out when the reference was not imported (instead of failing).</param>
public sealed record ArchiveColumn(string Property, ArchiveColumnKind Kind, string? Table = null, bool Required = false, bool DropRowIfMissing = false);

/// <summary>What a table hook can use while a campaign is exported.</summary>
public sealed record ArchiveExportScope(AppDbContext Db, ArchiveRowCodec Codec, CampaignArchiveExportContext Context);

/// <summary>What a table hook can use while a campaign is imported.</summary>
public sealed record ArchiveImportScope(ArchiveRowCodec Codec, CampaignArchiveImportContext Context);

/// <summary>
/// A table of the campaign archive: which rows belong to the campaign, its key and how each column that refers to
/// something else is rewritten. Every other mapped column travels as it is (<see cref="ArchiveRowCodec"/>), so a
/// table must account for every column of type <see cref="Guid"/>: a test checks it, so a new reference can never
/// travel unchanged and point at another campaign.
/// </summary>
public abstract class ArchiveTable
{
    /// <summary>Name of the table in the archive (<c>characters</c>, <c>mapPins</c>…), also the key of its id map.</summary>
    public required string Name { get; init; }

    /// <summary>Property of the own key (<c>Id</c>), or null for a table keyed by its campaign.</summary>
    public string? Key { get; init; } = "Id";

    /// <summary>Archived table whose id this table shares (the system part of a character uses the character's id).</summary>
    public string? KeyFrom { get; init; }

    public IReadOnlyList<ArchiveColumn> Columns { get; init; } = [];

    /// <summary>Guid properties that are not references at all (none so far).</summary>
    public IReadOnlyList<string> PlainGuids { get; init; } = [];

    public abstract Type EntityType { get; }

    /// <summary>The rows of the campaign in this table, read-only (also used to check an import).</summary>
    public abstract Task<IReadOnlyList<object>> LoadAsync(AppDbContext db, Guid campaignId, CancellationToken cancellationToken = default);

    internal abstract Task<JsonArray> ExportAsync(ArchiveExportScope scope, CancellationToken cancellationToken);

    internal abstract void MapIds(JsonArray rows, CampaignArchiveImportContext context);

    internal abstract IReadOnlyList<object> Build(JsonArray rows, ArchiveImportScope scope, IReadOnlyDictionary<string, ItemTemplate> catalog);

    internal IReadOnlySet<string> Handled() => Columns.Select(c => c.Property).Concat(Key is null ? [] : [Key]).ToHashSet(StringComparer.Ordinal);
}

/// <summary>An archived table of entities of type <typeparamref name="T"/>.</summary>
public sealed class ArchiveTable<T> : ArchiveTable
    where T : class
{
    /// <summary>The rows of the campaign (read-only queries).</summary>
    public required Func<AppDbContext, Guid, IQueryable<T>> Query { get; init; }

    /// <summary>Adds to an exported row whatever the generic columns cannot express.</summary>
    public Action<T, JsonObject, ArchiveExportScope>? OnExport { get; init; }

    /// <summary>Last step of an imported row (after its key and references); false leaves the row out.</summary>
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
                        // A catalog item (SRD or content pack) travels by its source and index, never by its content.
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

    internal override IReadOnlyList<object> Build(JsonArray rows, ArchiveImportScope scope, IReadOnlyDictionary<string, ItemTemplate> catalog)
    {
        var context = scope.Context;
        var handled = Handled();
        var built = new List<object>();
        var unresolvedItems = 0;
        foreach (var row in Rows(rows))
        {
            var entity = scope.Codec.Create<T>(row, handled, Name);
            if (Key is not null)
            {
                var oldId = ArchiveJson.Guid(row, ArchiveRowCodec.JsonName(Key));
                scope.Codec.Set(entity, Key, KeyFrom is null ? context.Find(Name, oldId)!.Value : context.Require(KeyFrom, oldId));
            }

            var keep = true;
            foreach (var column in Columns)
            {
                switch (column.Kind)
                {
                    case ArchiveColumnKind.Campaign:
                        scope.Codec.Set(entity, column.Property, context.CampaignId);
                        break;
                    case ArchiveColumnKind.UserRequired:
                        scope.Codec.Set(entity, column.Property, context.ImporterUserId);
                        break;
                    case ArchiveColumnKind.UserOptional:
                        scope.Codec.Set(entity, column.Property, null);
                        break;
                    case ArchiveColumnKind.Reference:
                        keep &= SetReference(entity, row, column, scope);
                        break;
                    case ArchiveColumnKind.Item:
                        if (!SetTemplate(entity, row, column, scope, catalog))
                        {
                            unresolvedItems++;
                        }

                        break;
                }
            }

            if (keep && (OnImport?.Invoke(entity, row, scope) ?? true))
            {
                built.Add(entity);
            }
        }

        if (unresolvedItems > 0)
        {
            context.Warn("Algunos objetos venían de un catálogo que este servidor no tiene: quedan como objetos hechos a mano, solo con su nombre.");
            context.Count("itemsWithoutCatalog", unresolvedItems);
        }

        context.Count(Name, built.Count);
        return built;
    }

    private static IEnumerable<JsonObject> Rows(JsonArray rows) =>
        rows.Select(r => r as JsonObject ?? throw CampaignArchiveErrors.Invalid("Una fila del archivo no es un objeto."));

    private bool SetReference(T entity, JsonObject row, ArchiveColumn column, ArchiveImportScope scope)
    {
        var oldId = ArchiveJson.OptionalGuid(row, ArchiveRowCodec.JsonName(column.Property));
        if (oldId is null)
        {
            if (column.Required)
            {
                throw CampaignArchiveErrors.Invalid($"Falta una referencia obligatoria en «{Name}».");
            }

            scope.Codec.Set(entity, column.Property, null);
            return true;
        }

        var newId = scope.Context.Find(column.Table!, oldId.Value);
        if (newId is null)
        {
            if (column.DropRowIfMissing)
            {
                return false;
            }

            if (column.Required)
            {
                throw CampaignArchiveErrors.Invalid($"El archivo tiene una referencia rota en «{Name}».");
            }
        }

        scope.Codec.Set(entity, column.Property, newId);
        return true;
    }

    /// <summary>Points the entry at the archive's homebrew item or at the catalog item with the same index; false when neither exists.</summary>
    private static bool SetTemplate(T entity, JsonObject row, ArchiveColumn column, ArchiveImportScope scope, IReadOnlyDictionary<string, ItemTemplate> catalog)
    {
        var oldId = ArchiveJson.OptionalGuid(row, ArchiveRowCodec.JsonName(column.Property));
        if (oldId is null)
        {
            scope.Codec.Set(entity, column.Property, null);
            return true;
        }

        if (scope.Context.Find(CoreArchiveTables.ItemTemplates, oldId.Value) is { } homebrew)
        {
            scope.Codec.Set(entity, column.Property, homebrew);
            return true;
        }

        var reference = row["$template"] as JsonObject;
        var index = reference is null ? null : ArchiveJson.OptionalString(reference, "index", 200);
        var source = reference is null ? null : ArchiveJson.OptionalString(reference, "source", CatalogSources.MaxLength);
        if (index is not null && catalog.TryGetValue(index, out var template) && template.Source == source)
        {
            scope.Codec.Set(entity, column.Property, template.Id);
            return true;
        }

        // Not in this server: the entry keeps its overrides and, so it is still recognizable, the name of the item.
        scope.Codec.Set(entity, column.Property, null);
        if (scope.Codec.GetOwned(entity, "Overrides", nameof(ItemOverrides.Name)) is null)
        {
            var name = reference is null ? null : ArchiveJson.OptionalString(reference, "name", 4096);
            name = string.IsNullOrWhiteSpace(name) ? "Objeto" : name.Trim();
            scope.Codec.SetOwned(entity, "Overrides", nameof(ItemOverrides.Name), name.Length > ItemLimits.NameMaxLength ? name[..ItemLimits.NameMaxLength] : name);
        }

        return false;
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

/// <summary>Exports and builds a set of archived tables (the core's or a game system's) as the <c>tables</c> object of the archive.</summary>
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

    /// <summary>
    /// The untracked entities of <paramref name="tables"/> read from <paramref name="source"/>: first every row gets its
    /// new id (so references in any order, a table to itself included, resolve), then the rows are built.
    /// Unknown tables in <paramref name="source"/> are ignored.
    /// </summary>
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
                _ => throw CampaignArchiveErrors.Invalid($"«{table.Name}» no es una lista."),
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

    /// <summary>The catalog items (no campaign) named by <c>$template</c> in the rows, by index (unique in the catalog).</summary>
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
