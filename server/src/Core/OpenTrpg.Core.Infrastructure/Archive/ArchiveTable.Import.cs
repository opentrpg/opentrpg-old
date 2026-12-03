using System.Text.Json.Nodes;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Archive;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Core.Infrastructure.Resources;

namespace OpenTrpg.Core.Infrastructure.Archive;

public sealed partial class ArchiveTable<T>
{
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
            context.Warn(Strings.ArchiveItemsWithoutCatalog);
            context.Count("itemsWithoutCatalog", unresolvedItems);
        }

        context.Count(Name, built.Count);
        return built;
    }

    private static IEnumerable<JsonObject> Rows(JsonArray rows) =>
        rows.Select(r => r as JsonObject ?? throw CampaignArchiveErrors.Invalid(Strings.ArchiveRowNotObject));

    private bool SetReference(T entity, JsonObject row, ArchiveColumn column, ArchiveImportScope scope)
    {
        var oldId = ArchiveJson.OptionalGuid(row, ArchiveRowCodec.JsonName(column.Property));
        if (oldId is null)
        {
            if (column.Required)
            {
                throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveReferenceMissing, Name));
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
                throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveReferenceBroken, Name));
            }
        }

        scope.Codec.Set(entity, column.Property, newId);
        return true;
    }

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

        scope.Codec.Set(entity, column.Property, null);
        if (scope.Codec.GetOwned(entity, "Overrides", nameof(ItemOverrides.Name)) is null)
        {
            var name = reference is null ? null : ArchiveJson.OptionalString(reference, "name", 4096);
            name = string.IsNullOrWhiteSpace(name) ? Strings.ArchiveItemFallbackName : name.Trim();
            scope.Codec.SetOwned(entity, "Overrides", nameof(ItemOverrides.Name), name.Length > ItemLimits.NameMaxLength ? name[..ItemLimits.NameMaxLength] : name);
        }

        return false;
    }
}
