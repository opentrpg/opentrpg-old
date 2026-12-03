using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Domain.Items;

public static class SystemData
{
    public static JsonObject Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return [];
        }

        try
        {
            return JsonNode.Parse(json) as JsonObject ?? [];
        }
        catch (JsonException)
        {
            return [];
        }
    }

    public static JsonObject Merge(JsonObject baseline, JsonObject? changes)
    {
        ArgumentNullException.ThrowIfNull(baseline);
        var result = (JsonObject)baseline.DeepClone();
        foreach (var (key, value) in changes ?? [])
        {
            if (value is null)
            {
                continue;
            }

            result[key] = value is JsonObject changed && result[key] is JsonObject current
                ? Merge(current, changed)
                : value.DeepClone();
        }

        return result;
    }

    public static JsonObject WithoutNulls(JsonObject json)
    {
        ArgumentNullException.ThrowIfNull(json);
        return new JsonObject(json
            .Where(p => p.Value is not null)
            .Select(p => KeyValuePair.Create(p.Key, WithoutNulls(p.Value))));
    }

    private static JsonNode? WithoutNulls(JsonNode? node) => node switch
    {
        JsonObject inner => WithoutNulls(inner),
        JsonArray array => new JsonArray(array.Select(WithoutNulls).ToArray()),
        _ => node?.DeepClone(),
    };
}
