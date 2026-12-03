using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

internal static class ItemJson
{
    public static JsonObject? Object(JsonObject? json, string name) => json?[name] as JsonObject;

    public static string? Text(JsonObject? json, string name) =>
        json?[name] is JsonValue value && value.GetValueKind() == JsonValueKind.String ? value.GetValue<string>() : null;

    public static int? Int(JsonObject? json, string name) =>
        json?[name] is JsonValue value && value.GetValueKind() == JsonValueKind.Number && value.TryGetValue<int>(out var number) ? number : null;

    public static bool? Bool(JsonObject? json, string name) =>
        json?[name] is JsonValue value && value.GetValueKind() is JsonValueKind.True or JsonValueKind.False ? value.GetValue<bool>() : null;

    public static IReadOnlyList<string>? Texts(JsonObject? json, string name) =>
        json?[name] is JsonArray array
            ? array.OfType<JsonValue>().Where(v => v.GetValueKind() == JsonValueKind.String).Select(v => v.GetValue<string>()).ToArray()
            : null;

    public static ItemRarity? Rarity(JsonObject? json) =>
        Text(json, "rarity") is { } text && Enum.TryParse<ItemRarity>(text, ignoreCase: true, out var rarity) && Enum.IsDefined(rarity) ? rarity : null;

    public static IReadOnlyList<ItemModifier>? Modifiers(JsonObject? json)
    {
        if (json?["modifiers"] is not JsonArray array)
        {
            return null;
        }

        var result = new List<ItemModifier>();
        foreach (var entry in array.OfType<JsonObject>())
        {
            if (Text(entry, "kind") is { } kind && Enum.TryParse<ItemModifierKind>(kind, ignoreCase: true, out var parsed) && Enum.IsDefined(parsed)
                && Int(entry, "value") is { } value)
            {
                result.Add(new ItemModifier(parsed, Text(entry, "target"), value));
            }
        }

        return result;
    }

    public static JsonArray Array(IEnumerable<string> values) => new(values.Select(v => (JsonNode?)JsonValue.Create(v)).ToArray());

    public static JsonArray Array(IEnumerable<ItemModifier> modifiers) => new(modifiers
        .Select(m => (JsonNode?)new JsonObject { ["kind"] = m.Kind.ToString(), ["target"] = m.Target, ["value"] = m.Value })
        .ToArray());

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
}
