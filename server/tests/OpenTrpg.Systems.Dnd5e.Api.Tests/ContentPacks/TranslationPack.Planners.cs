using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

internal static class TranslationPlannerPacks
{
    public const string ContentId = "umbra";

    public const string TranslationId = "umbra-es";

    public static JsonObject Content() => JsonNode.Parse("""
        {
          "formatVersion": 1, "system": "dnd5e", "id": "umbra", "name": "Umbra Sample", "version": "1.0.0",
          "feats": [{ "index": "umbra-steady", "name": "Steady Hand", "description": ["You gain focus."],
                      "abilityIncrease": { "amount": 1, "from": [] },
                      "localized": { "es": { "name": "Mano firme", "description": ["Obtienes concentración."] } } }],
          "optionalRules": [{ "index": "umbra-inspiration", "kind": "inspirationStack", "name": "Umbra inspiration", "description": ["It stacks."],
                              "parameters": [{ "index": "max", "name": "Maximum", "min": 2, "max": 10, "default": 3 }] }],
          "optionSets": [{ "setId": "umbra-marks", "name": "Marks",
                           "options": [{ "index": "umbra-mark-dusk", "name": "Dusk Mark", "description": ["A dusk mark."],
                                         "localized": { "es": { "name": "Marca del ocaso" } } }] }],
          "classes": [{ "extends": "fighter",
                        "levelChoices": [{ "level": 2, "key": "umbra-mark", "name": "Mark", "kind": "OptionSet", "setId": "umbra-marks", "choose": 1 }] }]
        }
        """)!.AsObject();

    public static JsonObject Translation() => JsonNode.Parse("""
        {
          "formatVersion": 1, "system": "dnd5e", "id": "umbra-es", "name": "Umbra in Spanish", "version": "1.0.0",
          "kind": "Translation", "language": "es", "translates": ["umbra", "srd"],
          "translations": {
            "feats": { "umbra-steady": { "name": "Pulso firme" } },
            "optionalRules": { "umbra-inspiration": { "name": "Inspiración umbría", "parameters": { "max": { "name": "Tope" } } } },
            "features": { "action-surge-1-use": { "name": "Oleada de acción" } }
          }
        }
        """)!.AsObject();
}
