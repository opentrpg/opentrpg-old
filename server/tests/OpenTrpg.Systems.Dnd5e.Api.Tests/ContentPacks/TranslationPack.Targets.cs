using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

internal static class TranslationTargetPacks
{
    public const string ContentId = "tenet";

    public static JsonObject Content()
    {
        var pack = JsonNode.Parse("""
            {
              "formatVersion": 1, "system": "dnd5e", "id": "tenet", "name": "Tenet Sample", "version": "1.0.0",
              "classes": [{ "index": "tenet-scribe", "name": "Scribe", "hitDie": 8, "multiclassing": {},
                            "features": [{ "index": "tenet-ink", "name": "Ink Sense", "level": 1, "description": ["You read ink."] }] }],
              "reference": { "languages": [{ "index": "tenet-script", "name": "Old Script", "description": ["A sample language."] }] },
              "optionSets": [{ "setId": "tenet-seals", "name": "Seals",
                               "options": [{ "index": "tenet-seal-wax", "name": "Wax Seal", "description": ["A wax seal."] }] }]
            }
            """)!.AsObject();
        pack["classes"]![0]!["levels"] = new JsonArray(Enumerable.Range(1, 20).Select(l => (JsonNode)new JsonObject { ["level"] = l }).ToArray());
        return pack;
    }

    public static JsonObject Translation() => JsonNode.Parse("""
        {
          "formatVersion": 1, "system": "dnd5e", "id": "tenet-es", "name": "Tenet in Spanish", "version": "1.0.0",
          "kind": "Translation", "language": "es", "translates": ["tenet"],
          "translations": {
            "features": { "tenet-ink": { "name": "Sentido de la tinta" } },
            "reference": { "tenet-script": { "name": "Escritura antigua" } },
            "optionSets": { "tenet-seals": { "name": "Sellos" } }
          }
        }
        """)!.AsObject();

    public static JsonObject Without(string part)
    {
        var pack = Content();
        pack["version"] = "1.0.1";
        switch (part)
        {
            case "features":
                pack["classes"]![0]!["features"] = new JsonArray();
                break;
            case "reference":
                pack["reference"] = new JsonObject { ["languages"] = new JsonArray() };
                break;
            default:
                pack["optionSets"]![0]!["setId"] = "tenet-stamps";
                break;
        }

        return pack;
    }
}
