using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

public static partial class StandalonePackSchema
{
    private static void TranslationVariant(JsonObject schema)
    {
        var properties = schema["properties"]!.AsObject();
        properties["kind"] = new JsonObject
        {
            ["enum"] = new JsonArray(nameof(ContentPackKind.Content), nameof(ContentPackKind.Translation)),
            ["default"] = nameof(ContentPackKind.Content),
        };
        var types = new JsonObject();
        foreach (var type in TranslationTypes.All)
        {
            types[type.Name] = new JsonObject { ["type"] = "object", ["additionalProperties"] = new JsonObject { ["type"] = "object" } };
        }

        properties["translations"] = new JsonObject { ["type"] = "object", ["properties"] = types, ["additionalProperties"] = false };
        var allowed = new JsonArray(
            "$schema", "formatVersion", "system", "id", "name", "language", "kind", "translates", "translations", "version", "attribution", "edition", "releasedOn");
        schema["allOf"] = new JsonArray(new JsonObject
        {
            ["if"] = new JsonObject
            {
                ["properties"] = new JsonObject { ["kind"] = new JsonObject { ["const"] = nameof(ContentPackKind.Translation) } },
                ["required"] = new JsonArray("kind"),
            },
            ["then"] = new JsonObject
            {
                ["required"] = new JsonArray("language", "translates", "translations"),
                ["propertyNames"] = new JsonObject { ["enum"] = allowed },
                ["properties"] = new JsonObject { ["translates"] = new JsonObject { ["type"] = "array", ["minItems"] = 1, ["items"] = Text() } },
            },
            ["else"] = new JsonObject { ["not"] = new JsonObject { ["anyOf"] = new JsonArray(Present("translates"), Present("translations")) } },
        });
    }

    private static JsonObject Present(string property) => new() { ["required"] = new JsonArray(property) };
}
