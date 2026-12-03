using System.Text.Encodings.Web;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;

namespace OpenTrpg.Core.Domain.Catalog;

public static partial class LocalizedText
{
    public const string DefaultLanguage = "en";

    public const string Empty = "{}";

    public const int MaxLanguages = 10;

    public const int LanguageMaxLength = 5;

    private static readonly JsonSerializerOptions JsonOptions = new() { Encoder = JavaScriptEncoder.UnsafeRelaxedJsonEscaping };

    public static bool IsLanguage(string? language) => language is not null && LanguagePattern().IsMatch(language);

    public static IReadOnlyDictionary<string, IReadOnlyDictionary<string, JsonElement>> Parse(string? json)
    {
        var result = new SortedDictionary<string, IReadOnlyDictionary<string, JsonElement>>(StringComparer.Ordinal);
        if (string.IsNullOrWhiteSpace(json))
        {
            return result;
        }

        try
        {
            using var document = JsonDocument.Parse(json);
            if (document.RootElement.ValueKind != JsonValueKind.Object)
            {
                return result;
            }

            foreach (var language in document.RootElement.EnumerateObject())
            {
                if (language.Value.ValueKind == JsonValueKind.Object)
                {
                    result[language.Name] = language.Value.EnumerateObject()
                        .ToDictionary(f => f.Name, f => f.Value.Clone(), StringComparer.Ordinal);
                }
            }
        }
        catch (JsonException)
        {
            return result;
        }

        return result;
    }

    public static string ToJson(JsonObject? localized)
    {
        var sorted = new JsonObject();
        foreach (var (language, texts) in (localized ?? []).OrderBy(l => l.Key, StringComparer.Ordinal))
        {
            if (texts is not JsonObject fields)
            {
                continue;
            }

            var entry = new JsonObject();
            foreach (var (field, value) in fields.OrderBy(f => f.Key, StringComparer.Ordinal))
            {
                if (Clean(value) is { } clean)
                {
                    entry[field] = clean;
                }
            }

            if (entry.Count > 0)
            {
                sorted[language] = entry;
            }
        }

        return sorted.ToJsonString(JsonOptions);
    }

    public static JsonObject? Merge(params JsonObject?[] parts)
    {
        var merged = new JsonObject();
        foreach (var (language, texts) in parts.OfType<JsonObject>().SelectMany(p => p))
        {
            var entry = merged[language] as JsonObject ?? [];
            merged[language] = entry;
            foreach (var (field, value) in texts as JsonObject ?? [])
            {
                entry[field] = value?.DeepClone();
            }
        }

        return merged.Count == 0 ? null : merged;
    }

    public static JsonObject? Rename(JsonObject? localized, string from, string to) =>
        localized is null
            ? null
            : new JsonObject(localized.Select(l => KeyValuePair.Create(
                l.Key,
                (JsonNode?)new JsonObject((l.Value as JsonObject ?? []).Select(f => KeyValuePair.Create(f.Key == from ? to : f.Key, f.Value?.DeepClone()))))));

    private static JsonNode? Clean(JsonNode? value) => value switch
    {
        JsonValue v when v.TryGetValue<string>(out var text) => text.Trim() is { Length: > 0 } trimmed ? JsonValue.Create(trimmed) : null,
        JsonArray a when a.Count > 0 => new JsonArray(a.Select(e => e is JsonValue s && s.TryGetValue<string>(out var t) ? JsonValue.Create(t.Trim()) : e?.DeepClone()).ToArray()),
        JsonObject o when o.Count > 0 => new JsonObject(o.Select(e => KeyValuePair.Create(e.Key, Clean(e.Value))).Where(e => e.Value is not null)),
        _ => null,
    };

    [GeneratedRegex("^[a-z]{2}(-[A-Z]{2})?$")]
    private static partial Regex LanguagePattern();
}
