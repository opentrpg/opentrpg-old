using System.Reflection;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Domain.Catalog;

public sealed class TranslatedEntity(object entity)
{
    public const string Texts = "texts";

    public const string Children = "children";

    public const string Entries = "entries";

    private const string LocalizedColumn = "LocalizedJson";

    private const string ColumnSuffix = "Json";

    private static readonly string[] Identities = ["key", "index", "id", "name"];

    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);

    private readonly Dictionary<string, JsonNode?> _columns = new(StringComparer.Ordinal);

    public JsonNode? Child(JsonNode? node, string name)
    {
        if (node is not null)
        {
            return node is JsonObject owner ? owner[name] : null;
        }

        if (Column(Pascal(name) + ColumnSuffix) is { } column)
        {
            return column is JsonObject wrapper && wrapper[name] is { } inner ? inner : column;
        }

        return ColumnNames().Select(Column).OfType<JsonObject>().Select(root => root[name]).FirstOrDefault(found => found is not null);
    }

    public JsonNode? Original(JsonNode? node, string name)
    {
        if (node is not null || Child(null, name) is not null)
        {
            return Child(node, name);
        }

        var property = entity.GetType().GetProperty(Pascal(name));
        return property?.GetMethod?.IsPublic == true ? JsonSerializer.SerializeToNode(property.GetValue(entity), Web) : null;
    }

    public static JsonObject? Entry(JsonNode? list, string key)
    {
        if (list is not JsonArray array)
        {
            return null;
        }

        var entries = array.OfType<JsonObject>().ToList();
        foreach (var identity in Identities)
        {
            if (entries.FirstOrDefault(e => Text(e[identity]) == key) is { } found)
            {
                return found;
            }
        }

        var keyed = entries.Any(e => Identities.Any(i => e[i] is not null));
        return !keyed && int.TryParse(key, out var position) && position >= 0 && position < array.Count ? array[position] as JsonObject : null;
    }

    public void Apply(string language, JsonElement patch)
    {
        if (patch.TryGetProperty(Texts, out var texts))
        {
            var localized = JsonNode.Parse(Read(LocalizedColumn) ?? LocalizedText.Empty) as JsonObject ?? [];
            Merge(localized, language, texts);
            Write(LocalizedColumn, localized.ToJsonString());
        }

        ApplyChildren(null, language, patch);
        foreach (var (name, column) in _columns.Where(c => c.Value is not null))
        {
            Write(name, column!.ToJsonString());
        }
    }

    private void ApplyChildren(JsonNode? node, string language, JsonElement patch)
    {
        if (!patch.TryGetProperty(Children, out var children))
        {
            return;
        }

        foreach (var child in children.EnumerateObject())
        {
            var target = Child(node, child.Name);
            if (child.Value.TryGetProperty(Entries, out var entries))
            {
                foreach (var entry in entries.EnumerateObject())
                {
                    if (Entry(target, entry.Name) is { } item)
                    {
                        ApplyNode(item, language, entry.Value);
                    }
                }
            }
            else if (target is JsonObject owner)
            {
                ApplyNode(owner, language, child.Value);
            }
        }
    }

    private void ApplyNode(JsonObject node, string language, JsonElement patch)
    {
        if (patch.TryGetProperty(Texts, out var texts))
        {
            var localized = node["localized"] as JsonObject ?? [];
            node["localized"] = localized;
            Merge(localized, language, texts);
        }

        ApplyChildren(node, language, patch);
    }

    private static void Merge(JsonObject localized, string language, JsonElement texts)
    {
        var entry = localized[language] as JsonObject ?? [];
        localized[language] = entry;
        foreach (var field in texts.EnumerateObject())
        {
            entry[field.Name] = JsonNode.Parse(field.Value.GetRawText());
        }
    }

    private IEnumerable<string> ColumnNames() => entity.GetType().GetProperties()
        .Where(p => p.PropertyType == typeof(string) && p.Name.EndsWith(ColumnSuffix, StringComparison.Ordinal) && p.Name != LocalizedColumn)
        .Select(p => p.Name);

    private JsonNode? Column(string name)
    {
        if (!_columns.TryGetValue(name, out var column))
        {
            try
            {
                column = Read(name) is { Length: > 0 } json ? JsonNode.Parse(json) : null;
            }
            catch (JsonException)
            {
                column = null;
            }

            _columns[name] = column;
        }

        return column;
    }

    private string? Read(string name) => Property(name)?.GetValue(entity) as string;

    private void Write(string name, string value)
    {
        if (Property(name) is { SetMethod: not null } property)
        {
            property.SetValue(entity, value);
        }
    }

    private PropertyInfo? Property(string name) => entity.GetType().GetProperty(name) is { PropertyType: var type } property && type == typeof(string) ? property : null;

    private static string Pascal(string name) => name.Length == 0 ? name : char.ToUpperInvariant(name[0]) + name[1..];

    private static string? Text(JsonNode? node) =>
        node is JsonValue value && value.TryGetValue<string>(out var text) ? text : null;
}
