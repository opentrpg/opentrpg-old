using System.Text.Json;

namespace OpenTrpg.Core.Domain.Catalog;

public static class CatalogSearchText
{
    public const string Separator = "\n";

    public static string Compose(IReadOnlyList<string> fields, IEnumerable<object?> originals, string? localizedJson, IEnumerable<JsonElement>? patches = null)
    {
        var texts = originals.SelectMany(Texts).ToList();
        texts.AddRange(LocalizedText.Parse(localizedJson).Values.SelectMany(l => Fields(fields, l)));
        foreach (var patch in patches ?? [])
        {
            if (patch.ValueKind == JsonValueKind.Object
                && patch.TryGetProperty(TranslatedEntity.Texts, out var own)
                && own.ValueKind == JsonValueKind.Object)
            {
                texts.AddRange(Fields(fields, own.EnumerateObject().ToDictionary(p => p.Name, p => p.Value, StringComparer.Ordinal)));
            }
        }

        return string.Join(Separator, texts.Select(SearchFolding.Fold).Where(t => t.Length > 0).Distinct(StringComparer.Ordinal));
    }

    public static string JsonKey(string property) => char.ToLowerInvariant(property[0]) + property[1..];

    private static IEnumerable<string?> Fields(IReadOnlyList<string> fields, IReadOnlyDictionary<string, JsonElement> values) =>
        fields.SelectMany(f => values.TryGetValue(JsonKey(f), out var value) ? Texts(value) : []);

    private static IEnumerable<string?> Texts(object? value) => value switch
    {
        string text => [text],
        JsonElement { ValueKind: JsonValueKind.String } element => [element.GetString()],
        JsonElement { ValueKind: JsonValueKind.Array } element => element.EnumerateArray().SelectMany(e => Texts(e)),
        IEnumerable<string> list => list,
        _ => [],
    };
}
