using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Search;

internal static class MultilingualSearchPack
{
    public const string Id = "glyph";

    public const string TranslationId = "glyph-es";

    public static JsonObject Content(string itemName = "Healing Tonic") => JsonNode.Parse($$"""
        {
          "formatVersion": 1, "system": "dnd5e", "id": "glyph", "name": "Glyph Sample", "version": "1.0.0",
          "items": [{ "index": "glyph-tonic", "name": "{{itemName}}", "category": "AdventuringGear", "subcategory": "Potion",
                      "localized": { "es": { "name": "Tónico sanador" } } }],
          "spells": [{ "index": "glyph-flare", "name": "Glyph Flare", "level": 0, "school": "evocation", "castingTime": "1 action",
                       "range": "30 feet", "components": ["V"], "duration": "Instantaneous", "description": ["A rune flares."],
                       "localized": { "es": { "name": "Destello rúnico" } } }],
          "creatures": [{ "index": "glyph-moth", "name": "Glyph Moth", "size": "Tiny", "type": "beast", "alignment": "unaligned",
                          "armorClass": 12, "hitPoints": 3, "hitDice": "1d4+1", "speed": { "walk": 5, "fly": 30 },
                          "abilities": { "str": 2, "dex": 15, "con": 12, "int": 2, "wis": 12, "cha": 4 }, "passivePerception": 11,
                          "challengeRating": 0, "xp": 10, "localized": { "es": { "name": "Polilla rúnica" } } }],
          "rules": [{ "index": "glyph-inks", "title": "Glyph Inks", "body": ["Inks fade."], "tags": ["ink"],
                      "localized": { "es": { "title": "Tintas rúnicas" } } }]
        }
        """)!.AsObject();

    public static JsonObject Translation() => JsonNode.Parse("""
        {
          "formatVersion": 1, "system": "dnd5e", "id": "glyph-es", "name": "Glyph in Spanish", "version": "1.0.0",
          "kind": "Translation", "language": "es", "translates": ["glyph"],
          "translations": {
            "items": { "glyph-tonic": { "name": "Poción de glifo Kz" } },
            "spells": { "glyph-flare": { "name": "Fulgor del glifo" } },
            "creatures": { "glyph-moth": { "name": "Mariposa nocturna" } },
            "rules": { "glyph-inks": { "title": "Tinturas mágicas", "tags": ["tinta"] } }
          }
        }
        """)!.AsObject();
}
