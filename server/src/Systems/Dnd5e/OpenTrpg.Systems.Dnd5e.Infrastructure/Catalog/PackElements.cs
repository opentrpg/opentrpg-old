using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal static class PackElements
{
    public static readonly IReadOnlyList<string> Types =
    [
        "abilityScoreMethods", "backgrounds", "classes", "conditions", "creatures", "feats", "hitPointModes", "items", "optionalRules",
        "options", "races", "rules", "skills", "sounds", "spells", "subclasses", "subraces", "traits",
    ];

    private static readonly JsonSerializerOptions Canonical = new(Dnd5eCatalogSystem.JsonOptions)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    private static readonly IReadOnlyDictionary<string, string> Nested = new Dictionary<string, string>(StringComparer.Ordinal)
    {
        ["classes"] = "subclasses",
        ["races"] = "subraces",
        ["optionSets"] = "options",
    };

    public static Dictionary<string, Dictionary<string, ContentPackElement>> Of(PackJson pack)
    {
        var result = ContentPackElements.Empty();
        if (JsonSerializer.SerializeToNode(pack, Canonical) is not JsonObject root)
        {
            return result;
        }

        foreach (var (key, value) in root)
        {
            if (value is not JsonArray array)
            {
                continue;
            }

            foreach (var element in array.OfType<JsonObject>())
            {
                if (Nested.TryGetValue(key, out var child) && element[child] is JsonArray inner)
                {
                    foreach (var nested in inner.OfType<JsonObject>())
                    {
                        Add(result, child, nested);
                    }

                    element.Remove(child);
                }

                Add(result, key, element);
            }
        }

        return result;
    }

    private static void Add(Dictionary<string, Dictionary<string, ContentPackElement>> result, string type, JsonObject element)
    {
        if (!Types.Contains(type) || Text(element, "index") is not { Length: > 0 } index)
        {
            return;
        }

        var content = element.DeepClone().AsObject();
        content.Remove("index");
        WithoutLocalized(content);
        var hash = Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(content.ToJsonString(Canonical)))[..8]);
        if (!result.TryGetValue(type, out var section))
        {
            section = new Dictionary<string, ContentPackElement>(StringComparer.Ordinal);
            result[type] = section;
        }

        section.TryAdd(index, new ContentPackElement(hash, Text(element, "name") ?? index, LocalNames(element)));
    }

    private static Dictionary<string, string>? LocalNames(JsonObject element)
    {
        if (element["localized"] is not JsonObject localized)
        {
            return null;
        }

        var names = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var (language, texts) in localized)
        {
            if (texts is JsonObject obj && Text(obj, "name") is { } name)
            {
                names[language] = name;
            }
        }

        return names.Count == 0 ? null : names;
    }

    private static void WithoutLocalized(JsonNode? node)
    {
        if (node is JsonObject obj)
        {
            obj.Remove("localized");
            foreach (var (_, value) in obj)
            {
                WithoutLocalized(value);
            }
        }
        else if (node is JsonArray array)
        {
            foreach (var item in array)
            {
                WithoutLocalized(item);
            }
        }
    }

    private static string? Text(JsonObject element, string property) =>
        element[property] is JsonValue value && value.TryGetValue<string>(out var text) && text.Trim() is { Length: > 0 } trimmed ? trimmed : null;
}
