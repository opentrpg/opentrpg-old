using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

internal static class TranslationPack
{
    public const string NestedId = "nidus-es";

    public const string SrdId = "srd-es-sample";

    public static JsonObject Nested() => JsonNode.Parse("""
        {
          "formatVersion": 1, "system": "dnd5e", "id": "nidus-es", "name": "Nidus in Spanish", "version": "1.0.0",
          "kind": "Translation", "language": "es", "translates": ["nidus"],
          "translations": {
            "classes": { "nidus-keeper": { "name": "Guardián del nido", "resources": { "nidus-sparks": { "name": "Chispitas" } } } },
            "creatures": { "nidus-moth": { "actions": { "Dust": { "name": "Polvillo" } } } },
            "items": { "nidus-staff": { "name": "Bastón del nido", "modes": { "tip": { "name": "Puntera" } } } },
            "backgrounds": { "nidus-watcher": { "personality": { "traits": { "0": { "text": "Miro el cielo." } } } } }
          }
        }
        """)!.AsObject();

    public static JsonObject Srd(string id = SrdId, string spell = "acid-arrow", string spellName = "Flecha ácida") => JsonNode.Parse($$"""
        {
          "formatVersion": 1, "system": "dnd5e", "id": "{{id}}", "name": "SRD sample in Spanish", "version": "1.0.0",
          "kind": "Translation", "language": "es", "translates": ["srd"],
          "translations": {
            "spells": { "{{spell}}": { "name": "{{spellName}}" } },
            "features": { "rage": { "name": "Furia" } }
          }
        }
        """)!.AsObject();
}
