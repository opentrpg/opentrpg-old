using System.Runtime.CompilerServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

internal static partial class SrdSnapshot
{
    private static List<(string Key, JsonObject Row)> Rows(AppDbContext db, IEntityType entityType)
    {
        var set = (IQueryable)typeof(DbContext).GetMethod(nameof(DbContext.Set), Type.EmptyTypes)!.MakeGenericMethod(entityType.ClrType).Invoke(db, null)!;
        var key = entityType.FindPrimaryKey()!.Properties;
        var isItem = entityType.ClrType == typeof(ItemTemplate);
        var result = new List<(string Key, JsonObject Row)>();
        foreach (var entity in set.Cast<object>().ToList())
        {
            if (isItem && ((ItemTemplate)entity).CampaignId is not null)
            {
                continue;
            }

            var row = new JsonObject();
            foreach (var property in entityType.GetProperties().Where(p => !p.IsShadowProperty()).OrderBy(p => p.Name, StringComparer.Ordinal))
            {
                if ((isItem && ItemColumnsLeftOut.Contains(property.Name)) || ColumnsLeftOut.Contains(property.Name))
                {
                    continue;
                }

                var value = property.PropertyInfo?.GetValue(entity) ?? property.FieldInfo?.GetValue(entity);
                row[property.Name] = value is string text && property.Name.EndsWith("Json", StringComparison.Ordinal) && TryParse(text) is { } json
                    ? json
                    : JsonSerializer.SerializeToNode(value, ValueOptions);
            }

            if (isItem)
            {
                WithRuleColumns(row, (ItemTemplate)entity);
            }

            WithRenamedColumns(entityType.ClrType.Name, row);
            if (entityType.ClrType == typeof(CreatureDefinition) && row["DataJson"]?["speeds"] is JsonObject speeds)
            {
                WithPlainSpeeds(speeds);
            }

            if (entityType.ClrType == typeof(CreatureDefinition) && row["DataJson"] is JsonObject creature)
            {
                WithoutAcceptedCreatureFields(creature);
            }

            if (row["Source"] is { } source && source.GetValue<string>() != Dnd5eCatalogSources.Srd)
            {
                continue;
            }

            var keyText = isItem
                ? ((ItemTemplate)entity).Index ?? string.Empty
                : string.Join("/", key.Select(p => Convert.ToString(p.PropertyInfo?.GetValue(entity), System.Globalization.CultureInfo.InvariantCulture)));
            result.Add((keyText, row));
        }

        return result.OrderBy(r => r.Key, StringComparer.Ordinal).ToList();
    }

    private static void WithPlainSpeeds(JsonObject speeds)
    {
        foreach (var (mode, speed) in speeds.ToList())
        {
            if (speed is JsonObject { Count: 2 } tagged && tagged["tags"] is JsonArray { Count: 0 })
            {
                speeds[mode] = tagged["value"]?.DeepClone();
            }
        }
    }

    private static JsonNode? TryParse(string text)
    {
        try
        {
            return JsonNode.Parse(text);
        }
        catch (JsonException)
        {
            return null;
        }
    }

    private static string Digest(JsonObject row) =>
        Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(Canonical(row)?.ToJsonString() ?? "null")))[..16];

    private static JsonNode? Canonical(JsonNode? node)
    {
        switch (node)
        {
            case JsonObject o:
                var result = new JsonObject();
                foreach (var (name, value) in o.OrderBy(p => p.Key, StringComparer.Ordinal))
                {
                    var canonical = Canonical(value);
                    if (canonical is null
                        || (canonical is JsonValue v && v.GetValueKind() == JsonValueKind.False)
                        || canonical is JsonArray { Count: 0 }
                        || canonical is JsonObject { Count: 0 })
                    {
                        continue;
                    }

                    result[name] = canonical;
                }

                return result;
            case JsonArray a:
                return new JsonArray(a.Select(Canonical).ToArray());
            case null:
                return null;
            default:
                return node.DeepClone();
        }
    }

    private static bool Is(JsonObject row, string property, string value) =>
        row[property] is JsonValue v && v.GetValueKind() == JsonValueKind.String && v.GetValue<string>() == value;

    private static bool Contains(JsonObject row, string property, string value) =>
        row[property] is JsonArray a && a.Any(e => e is JsonValue v && v.GetValueKind() == JsonValueKind.String && v.GetValue<string>() == value);
}
