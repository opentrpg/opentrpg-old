using System.Text.Json;

namespace OpenTrpg.Core.Domain.Catalog;

public sealed record ContentPackElement(string Hash, string Name);

public static class ContentPackElements
{
    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web);

    public static Dictionary<string, Dictionary<string, ContentPackElement>> Empty() => new(StringComparer.Ordinal);

    public static Dictionary<string, Dictionary<string, ContentPackElement>> Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return Empty();
        }

        try
        {
            var parsed = JsonSerializer.Deserialize<Dictionary<string, Dictionary<string, ContentPackElement>>>(json, Options) ?? [];
            return parsed.ToDictionary(
                e => e.Key,
                e => new Dictionary<string, ContentPackElement>(e.Value, StringComparer.Ordinal),
                StringComparer.Ordinal);
        }
        catch (JsonException)
        {
            return Empty();
        }
    }

    public static string Serialize(Dictionary<string, Dictionary<string, ContentPackElement>> elements) =>
        JsonSerializer.Serialize(elements, Options);

    public static ContentPackElement? Find(Dictionary<string, Dictionary<string, ContentPackElement>> elements, string type, string index) =>
        elements.TryGetValue(type, out var section) ? section.GetValueOrDefault(index) : null;
}
