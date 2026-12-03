using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

internal static class LocalizedPack
{
    public const string Id = "lumen";

    public static JsonObject Build()
    {
        var pack = JsonNode.Parse("""
        {
          "formatVersion": 1, "system": "dnd5e", "id": "lumen", "name": "Lumen Sample", "version": "1.0.0",
          "localized": { "es": { "name": "Muestra Lumen" } },
          "classes": [
            { "index": "lumen-warden", "name": "Light Warden", "hitDie": 10, "multiclassing": {},
              "description": ["Wardens keep the lamps lit."],
              "localized": { "es": { "name": "Guardián de luz", "description": ["Los guardianes mantienen las lámparas."] } },
              "features": [{ "index": "lumen-vigil", "name": "Vigil", "level": 1, "description": ["You stay awake."],
                             "localized": { "es": { "name": "Vigilia" } } }],
              "subclasses": [{ "index": "lumen-dawn", "name": "Dawn Oath", "description": ["Sample text."],
                               "localized": { "es": { "name": "Juramento del alba" } } }] }
          ],
          "feats": [{ "index": "lumen-steady", "name": "Steady Hand", "description": ["You gain focus."], "trigger": "When you aim",
                      "localized": { "es": { "name": "Mano firme", "trigger": "Cuando apuntas" } } }],
          "races": [
            { "index": "lumen-mossling", "name": "Mossling", "speed": 25, "size": "Small", "age": "They live long.",
              "localized": { "es": { "name": "Musguito", "age": "Viven mucho." }, "pt-BR": { "name": "Musgueiro" } },
              "traits": [{ "index": "lumen-moss-skin", "name": "Moss Skin", "description": ["Soft skin."],
                           "localized": { "es": { "name": "Piel de musgo" } } }],
              "subraces": [{ "index": "lumen-deep-mossling", "name": "Deep Mossling", "localized": { "es": { "name": "Musguito hondo" } } }] }
          ],
          "traits": [{ "index": "lumen-glow", "name": "Glow", "description": ["You shine."], "races": ["lumen-mossling"],
                       "localized": { "es": { "name": "Brillo" } } }],
          "backgrounds": [{ "index": "lumen-keeper", "name": "Lamp Keeper", "featureName": "Night Shift", "featureDescription": ["You work at night."],
                            "localized": { "es": { "name": "Farolero", "featureName": "Turno de noche" } } }],
          "spells": [{ "index": "lumen-spark", "name": "Spark", "level": 0, "school": "evocation", "castingTime": "1 action", "range": "30 feet",
                       "components": ["V"], "duration": "Instantaneous", "description": ["A spark flies."],
                       "localized": { "es": { "name": "Chispa", "description": ["Salta una chispa."] } } }],
          "items": [{ "index": "lumen-lamp", "name": "Warden Lamp", "category": "AdventuringGear", "subcategory": "Lamp", "description": ["A lamp."],
                      "localized": { "es": { "name": "Lámpara del guardián", "subcategory": "Lámpara" } } }],
          "conditions": [{ "index": "lumen-dazzled", "name": "Dazzled", "description": ["You see spots."],
                           "localized": { "es": { "name": "Deslumbrado", "description": ["Ves manchas."] } } }],
          "rules": [{ "index": "lumen-lamps", "title": "Lamps", "body": ["Lamps burn oil."], "tags": ["light", "oil"],
                      "localized": { "es": { "title": "Lámparas", "tags": ["luz", "aceite"] } } }],
          "reference": { "languages": [{ "index": "lumen-glimmer", "name": "Glimmer", "description": ["A sample language."],
                                         "localized": { "es": { "name": "Destello" } } }] },
          "creatures": [{ "index": "lumen-moth", "name": "Lamp Moth", "size": "Tiny", "type": "beast", "subtype": "insect", "alignment": "unaligned",
                          "armorClass": 12, "hitPoints": 3, "hitDice": "1d4+1", "speed": { "walk": 5, "fly": 30 },
                          "abilities": { "str": 2, "dex": 15, "con": 12, "int": 2, "wis": 12, "cha": 4 }, "passivePerception": 11,
                          "challengeRating": 0, "xp": 10, "description": ["It loves light."],
                          "localized": { "es": { "name": "Polilla de lámpara", "subtype": "insecto" } } }],
          "optionalRules": [{ "index": "lumen-inspiration", "kind": "inspirationStack", "name": "Bright inspiration", "description": ["It stacks."],
                              "localized": { "es": { "name": "Inspiración brillante" } },
                              "parameters": [{ "index": "max", "name": "Maximum", "min": 2, "max": 10, "default": 3,
                                               "localized": { "es": { "name": "Máximo" } } }] }],
          "abilityScoreMethods": [{ "index": "lumen-array", "kind": "array", "name": "Lamp array", "values": [15, 14, 13, 12, 10, 8],
                                    "localized": { "es": { "name": "Serie de lámpara" } } }],
          "hitPointModes": [{ "index": "lumen-average", "kind": "fixed", "name": "Lamp average", "localized": { "es": { "name": "Media de lámpara" } } }],
          "rollTables": [{ "key": "lumen-flicker", "name": "Flicker", "dice": "d4", "classIndex": "lumen-warden",
                           "entries": [{ "from": 1, "to": 4, "text": "The lamp flickers." }], "localized": { "es": { "name": "Parpadeo" } } }]
        }
        """)!.AsObject();
        pack["classes"]![0]!["levels"] = new JsonArray(Enumerable.Range(1, 20).Select(l => (JsonNode)new JsonObject { ["level"] = l }).ToArray());
        return pack;
    }

    public static JsonObject SpanishOriginal() => JsonNode.Parse("""
        {
          "formatVersion": 1, "system": "dnd5e", "id": "sombra", "name": "Muestra Sombra", "version": "1.0.0", "language": "es",
          "localized": { "en": { "name": "Shadow Sample" } },
          "conditions": [{ "index": "sombra-velado", "name": "Velado", "description": ["No te ven bien."],
                           "localized": { "en": { "name": "Veiled" } } }]
        }
        """)!.AsObject();
}
