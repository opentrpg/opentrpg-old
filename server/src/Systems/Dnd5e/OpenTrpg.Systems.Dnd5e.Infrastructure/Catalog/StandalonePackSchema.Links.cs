using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

public static partial class StandalonePackSchema
{
    private const string DefsPrefix = "#/$defs/";

    private static IEnumerable<(string Key, JsonNode Node)> Canonical(List<Occurrence> occurrences)
    {
        foreach (var group in occurrences.GroupBy(o => o.Key, StringComparer.Ordinal))
        {
            var merged = group.First().Node.DeepClone();
            if (merged["properties"] is JsonObject properties)
            {
                foreach (var (name, value) in properties.ToList())
                {
                    if (IsPointer(value) && group.Select(o => o.Node["properties"]?[name]).FirstOrDefault(v => v is not null && !IsPointer(v)) is { } full)
                    {
                        properties[name] = full.DeepClone();
                    }
                }
            }

            yield return (group.Key, merged);
        }
    }

    private static bool IsPointer(JsonNode? node) =>
        node is JsonObject obj && obj["$ref"]?.GetValue<string>() is { } pointer && !pointer.StartsWith(DefsPrefix, StringComparison.Ordinal);

    private static bool Within(string pointer, string path) =>
        pointer == path || pointer.StartsWith($"{path}/", StringComparison.Ordinal);

    private static void Relink(JsonNode? node, Dictionary<string, string> hoisted)
    {
        if (node is JsonArray array)
        {
            foreach (var item in array)
            {
                Relink(item, hoisted);
            }
        }
        else if (node is JsonObject obj)
        {
            if (obj["$ref"]?.GetValue<string>() is { } pointer && !pointer.StartsWith(DefsPrefix, StringComparison.Ordinal)
                && hoisted.Keys.Where(path => Within(pointer, path)).MaxBy(path => path.Length) is { } prefix)
            {
                obj["$ref"] = hoisted[prefix] + pointer[prefix.Length..];
            }

            foreach (var (_, value) in obj.ToList())
            {
                Relink(value, hoisted);
            }
        }
    }

    private sealed record Occurrence(string Key, string Path, JsonNode Node);
}
