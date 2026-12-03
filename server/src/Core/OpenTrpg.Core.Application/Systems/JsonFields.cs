using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Systems;

public static class JsonFields
{
    public static Dictionary<string, JsonElement> From(JsonObject? fields)
    {
        var result = new Dictionary<string, JsonElement>(StringComparer.Ordinal);
        foreach (var (key, value) in fields ?? [])
        {
            result[key] = JsonSerializer.SerializeToElement(value);
        }

        return result;
    }

    public static JsonObject ToObject(IReadOnlyDictionary<string, JsonElement>? fields)
    {
        var result = new JsonObject();
        foreach (var (key, value) in fields ?? new Dictionary<string, JsonElement>())
        {
            result[key] = JsonNode.Parse(value.GetRawText());
        }

        return result;
    }

    public static JsonElement ToElement(IReadOnlyDictionary<string, JsonElement>? fields) =>
        JsonSerializer.SerializeToElement(fields ?? new Dictionary<string, JsonElement>());
}
