using System.Text.Json.Nodes;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdClassPanels
{
    private static JsonArray Wizard() =>
    [
        Action("arcane-recovery", "arcane-recovery", "Arcane Recovery", null, "book", Cost("arcane-recovery"),
            new JsonObject { ["kind"] = "recoverSlots", ["budget"] = "halfClassLevelUp", ["maxSlotLevel"] = 5 }),
        List("spellbook", "spellcasting-wizard", "book", "spellbook", null),
    ];

    private static JsonArray Evocation() =>
    [
        From(10, Note("empowered-evocation", "empowered-evocation", "Damage bonus on one roll of a wizard evocation spell", Values(("bonus", (JsonNode)"mod:int")))),
    ];

    private static JsonArray Sorcerer() =>
    [
        From(2, Counter("sorcery-points", "font-of-magic", "sorcery-points", "star")),
        From(2, Action("create-spell-slot", "flexible-casting-creating-spell-slots", "Create Spell Slot", "bonus", "bolt", null, new JsonObject
        {
            ["kind"] = "convert", ["from"] = "sorcery-points", ["to"] = "slot", ["table"] = Table((1, 2), (2, 3), (3, 5), (4, 7), (5, 9)),
        })),
        From(2, Action("convert-spell-slot", "flexible-casting-converting-spell-slot", "Convert Spell Slot", "bonus", "bolt", null, new JsonObject
        {
            ["kind"] = "convert", ["from"] = "slot", ["to"] = "sorcery-points",
            ["table"] = Table((1, 1), (2, 2), (3, 3), (4, 4), (5, 5), (6, 6), (7, 7), (8, 8), (9, 9)),
        })),
        From(3, List("metamagic", "metamagic-1", "star", "classFeatures", "metamagic")),
    ];

    private static JsonArray Draconic() =>
    [
        Note("draconic-resilience", "draconic-resilience", "Extra hit points from this class; AC 13 + Dexterity modifier without armor", Values(("hit-points", (JsonNode)"classLevel"))),
        From(6, Note("elemental-affinity", "elemental-affinity", "Damage bonus on one roll of a spell of your ancestry's damage type", Values(("bonus", (JsonNode)"mod:cha")))),
    ];

    private static JsonArray Warlock() =>
    [
        From(2, List("eldritch-invocations", "eldritch-invocations", "eye", "classFeatures", "eldritch-invocations",
            Values(("known", ByLevel((2, 2), (5, 3), (7, 4), (9, 5), (12, 6), (15, 7), (18, 8)))))),
        From(3, List("pact-boon", "pact-boon", "book", "classFeatures", "pact-boons")),
        From(11, Note("mystic-arcanum", "mystic-arcanum-6th-level", "Highest spell level of your arcanum spells, each cast once per long rest",
            Values(("spell-level", ByLevel((11, 6), (13, 7), (15, 8), (17, 9)))))),
    ];

    private static JsonArray Fiend() =>
    [
        Note("dark-ones-blessing", "dark-ones-blessing", "Temporary hit points when you reduce a hostile creature to 0 hit points (minimum 1)",
            Values(("temporary-hit-points", (JsonNode)"mod:cha+classLevel"))),
    ];

    private static JsonArray Bard() =>
    [
        new JsonObject
        {
            ["id"] = "bardic-inspiration", ["kind"] = "die", ["feature"] = "bardic-inspiration-d6", ["actionKind"] = "bonus", ["icon"] = "music",
            ["resource"] = "bardic-inspiration",
        },
        From(2, new JsonObject
        {
            ["id"] = "song-of-rest", ["kind"] = "die", ["feature"] = "song-of-rest-d6", ["icon"] = "music",
            ["byLevel"] = new JsonObject { ["2"] = "d6", ["9"] = "d8", ["13"] = "d10", ["17"] = "d12" },
        }),
    ];

    private static JsonArray Lore() =>
    [
        From(3, Action("cutting-words", "cutting-words", "Cutting Words", "reaction", "music", Cost("bardic-inspiration"))),
    ];
}
