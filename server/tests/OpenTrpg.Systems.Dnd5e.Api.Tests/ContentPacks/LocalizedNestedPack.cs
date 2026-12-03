using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

internal static class LocalizedNestedPack
{
    public const string Id = "nidus";

    public static JsonObject Build()
    {
        var pack = JsonNode.Parse("""
        {
          "formatVersion": 1, "system": "dnd5e", "id": "nidus", "name": "Nidus Sample", "version": "1.0.0",
          "classes": [
            { "index": "nidus-keeper", "name": "Nest Keeper", "hitDie": 8, "multiclassing": {}, "description": ["Keepers tend nests."],
              "resources": [{ "key": "nidus-sparks", "name": "Sparks", "max": 2, "recharge": "Custom", "rechargeText": "At dawn",
                              "localized": { "es": { "name": "Chispas", "rechargeText": "Al alba" } } }],
              "panel": [
                { "id": "nidus-watch", "kind": "note", "text": "Keep watch.", "values": { "v": "1" }, "labels": { "v": "Watch" },
                  "localized": { "es": { "text": "Vigila.", "labels": { "v": "Guardia" } } } },
                { "id": "nidus-flare", "kind": "action", "label": "Flare", "localized": { "es": { "label": "Destello" } },
                  "effects": [{ "kind": "roll", "expr": "1d4", "label": "Glow roll", "localized": { "es": { "label": "Tirada de brillo" } } }] }],
              "startingEquipment": { "choices": [{ "description": "Pick a tool", "localized": { "es": { "description": "Elige una herramienta" } },
                "options": [
                  { "label": "A staff", "localized": { "es": { "label": "Un bastón" } }, "items": [{ "item": "nidus-staff" }] },
                  { "label": "A pouch", "items": [{ "item": "nidus-pouch", "name": "Stone pouch", "localized": { "es": { "name": "Bolsa de piedras" } } }] }] }] },
              "features": [
                { "index": "nidus-twin", "name": "Twin Shape", "level": 1, "description": ["You take a moth shape."],
                  "entity": { "key": "nidus-shape", "kind": "form", "name": "Moth Shape", "forms": { "creatureIndexes": ["nidus-moth"] },
                              "localized": { "es": { "name": "Forma de polilla" } } } },
                { "index": "nidus-friend", "name": "Moth Friend", "level": 1, "description": ["A moth follows you."],
                  "companion": { "creatures": { "indexes": ["nidus-moth"] },
                                 "stats": { "hitPoints": "self:hp", "armorClass": "self:ac", "attackBonus": "owner:prof", "damageBonus": "owner:prof", "saves": "owner:prof" },
                                 "growth": { "featuresByLevel": { "1": "It follows you." }, "localized": { "es": { "featuresByLevel": { "1": "Te sigue." } } },
                                             "archetypes": [{ "key": "glow", "name": "Glow", "featuresByLevel": { "1": "It glows." },
                                                              "localized": { "es": { "name": "Brillo", "featuresByLevel": { "1": "Brilla." } } } }] } } }] }
          ],
          "races": [
            { "index": "nidus-folk", "name": "Nest Folk", "speed": 30, "size": "Medium", "languages": ["Common"],
              "traits": [{ "index": "nidus-heat-trait", "name": "Inner Heat", "description": ["You run hot."],
                "resource": { "key": "nidus-glow", "name": "Glow", "max": 1, "recharge": "LongRest", "localized": { "es": { "name": "Resplandor" } } },
                "counters": [{ "key": "nidus-heat", "name": "Heat", "max": "10", "sources": [{ "on": "DamageTaken" }],
                               "thresholds": [{ "at": 5, "label": "Warm", "localized": { "es": { "label": "Templado" } } }],
                               "localized": { "es": { "name": "Calor" } } }],
                "counterActions": [{ "key": "nidus-vent", "name": "Vent", "counter": "nidus-heat", "add": "2", "localized": { "es": { "name": "Desahogo" } } }] }] }
          ],
          "creatures": [
            { "index": "nidus-moth", "name": "Nest Moth", "size": "Tiny", "type": "beast", "alignment": "unaligned", "armorClass": 12, "hitPoints": 3,
              "hitDice": "1d4+1", "speed": { "walk": 5, "fly": 30 }, "abilities": { "str": 2, "dex": 15, "con": 12, "int": 2, "wis": 12, "cha": 4 },
              "passivePerception": 11, "challengeRating": 0, "xp": 10, "languages": "None", "senses": { "darkvision": "30 ft." },
              "localized": { "es": { "languages": "Ninguno", "senses": { "darkvision": "9 m" } } },
              "actions": [{ "name": "Dust", "description": "It sheds dust.", "localized": { "es": { "name": "Polvo", "description": "Suelta polvo." } } }] }
          ],
          "items": [
            { "index": "nidus-staff", "name": "Nest Staff", "defaultMode": "tip",
              "modes": [
                { "key": "tip", "name": "Tip", "localized": { "es": { "name": "Punta" } },
                  "weapon": { "category": "martial", "range": "melee", "damage": "1d6", "damageType": "piercing" } },
                { "key": "butt", "name": "Butt", "weapon": { "category": "martial", "range": "melee", "damage": "1d4", "damageType": "bludgeoning" } }] },
            { "index": "nidus-pouch", "name": "Nest Pouch", "category": "AdventuringGear", "localized": { "es": { "name": "Bolsa del nido" } } }
          ],
          "backgrounds": [
            { "index": "nidus-watcher", "name": "Sky Watcher", "featureName": "Omens", "featureDescription": ["You read the sky."],
              "personality": { "traits": [{ "text": "I watch the sky.", "localized": { "es": { "text": "Vigilo el cielo." } } }, "I rest."] },
              "optionalTables": [{ "key": "nidus-omens", "name": "Omens", "localized": { "es": { "name": "Augurios" } }, "entries": ["A bird.", "A cloud."] }] }
          ]
        }
        """)!.AsObject();
        pack["classes"]![0]!["levels"] = new JsonArray(Enumerable.Range(1, 20).Select(l => (JsonNode)new JsonObject { ["level"] = l }).ToArray());
        return pack;
    }
}
