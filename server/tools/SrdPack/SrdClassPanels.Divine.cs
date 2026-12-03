using System.Text.Json.Nodes;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdClassPanels
{
    private static JsonArray Paladin() =>
    [
        Note("divine-sense", "divine-sense", "Uses per long rest", Values(("uses", (JsonNode)"1+mod:cha"))),
        new JsonObject
        {
            ["id"] = "lay-on-hands", ["kind"] = "pool", ["feature"] = "lay-on-hands", ["actionKind"] = "action", ["icon"] = "heal",
            ["resource"] = "lay-on-hands", ["spend"] = "slider", ["targets"] = new JsonArray("self", "other"),
        },
        From(2, Action("divine-smite", "divine-smite", "Divine Smite", null, "sword", null, new JsonObject
        {
            ["kind"] = "spendSlotForDice", ["baseDice"] = "2d8", ["dicePerLevel"] = "1d8", ["cap"] = 5, ["bonusVs"] = "1d8",
        })),
        From(3, Counter("channel-divinity", "channel-divinity", "channel-divinity", "star")),
        From(6, Note("aura-of-protection", "aura-of-protection", "Saving throw bonus for you and friendly creatures within range (minimum +1)",
            Values(("bonus", (JsonNode)"mod:cha"), ("range", ByLevel((6, 10), (18, 30)))))),
        From(10, Note("aura-of-courage", "aura-of-courage", "You and friendly creatures within range can't be frightened",
            Values(("range", ByLevel((10, 10), (18, 30)))))),
        From(11, Note("improved-divine-smite", "improved-divine-smite", "Extra radiant damage on every melee weapon hit",
            Values(("dice", (JsonNode)"1d8")))),
        From(14, Note("cleansing-touch", "cleansing-touch", "Uses per long rest (minimum 1)", Values(("uses", (JsonNode)"mod:cha")))),
    ];

    private static JsonArray Devotion() =>
    [
        From(3, Action("sacred-weapon", "channel-divinity-sacred-weapon", "Sacred Weapon", "action", "sword", Cost("channel-divinity"), State("sacred-weapon", 10))),
        From(3, Action("turn-the-unholy", "channel-divinity-turn-the-unholy", "Turn the Unholy", "action", "star", Cost("channel-divinity"))),
    ];

    private static JsonArray Cleric() =>
    [
        From(2, Counter("channel-divinity", "channel-divinity-1-rest", "channel-divinity", "star")),
        From(2, Action("turn-undead", "channel-divinity-turn-undead", "Turn Undead", "action", "star", Cost("channel-divinity"))),
        From(5, Note("destroy-undead", "destroy-undead-cr-1-2-or-below", "Turned undead of this challenge rating or lower are destroyed",
            Values(("cr", Texts((5, "1/2"), (8, "1"), (11, "2"), (14, "3"), (17, "4")))))),
        MaxLevel(19, From(10, Action("divine-intervention", "divine-intervention", "Divine Intervention", "action", "star", null, new JsonObject
        {
            ["kind"] = "roll", ["expr"] = "1d100", ["label"] = "Divine Intervention",
            ["compare"] = new JsonObject { ["op"] = "<=", ["value"] = "classLevel" },
        }))),
        From(20, Note("divine-intervention-improvement", "divine-intervention-improvement", "Divine Intervention succeeds automatically")),
    ];

    private static JsonArray Life() =>
    [
        Note("disciple-of-life", "disciple-of-life", "Healing spells of 1st level or higher restore 2 + the spell's level extra hit points"),
        From(2, Action("preserve-life", "channel-divinity-preserve-life", "Preserve Life", "action", "heal", Cost("channel-divinity"),
            new JsonObject { ["kind"] = "heal", ["expr"] = "5*classLevel", ["target"] = "other" })),
        From(8, Note("divine-strike", "divine-strike", "Extra radiant damage once per turn on a weapon hit",
            Values(("dice", Texts((8, "1d8"), (14, "2d8")))))),
    ];

    private static JsonArray Druid() =>
    [
        From(2, Action("wild-shape", "wild-shape-cr-1-4-or-below-no-flying-or-swim-speed", "Wild Shape", "action", "paw", Cost("wild-shape"),
            new JsonObject { ["kind"] = "state", ["key"] = "wild-shape" })),
        From(2, new JsonObject
        {
            ["id"] = "wild-shape-forms", ["kind"] = "list", ["feature"] = "wild-shape-cr-1-4-or-below-no-flying-or-swim-speed", ["icon"] = "paw",
            ["source"] = "beasts",
            ["values"] = WildShapeValues(),
            ["labels"] = LabelsFor(WildShapeValues()),
        }),
        From(20, Note("archdruid", "archdruid", "Unlimited Wild Shape; ignore the verbal and somatic components of druid spells")),
    ];

    private static JsonArray Land() =>
    [
        From(2, Action("natural-recovery", "natural-recovery", "Natural Recovery", null, "moon", Cost("natural-recovery"),
            new JsonObject { ["kind"] = "recoverSlots", ["budget"] = "halfClassLevelUp", ["maxSlotLevel"] = 5 })),
    ];

    private static JsonObject WildShapeValues() => Values(
        ("max-cr", Texts((2, "1/4"), (4, "1/2"), (8, "1"))),
        ("swim", ByLevel((2, 0), (4, 1))),
        ("fly", ByLevel((2, 0), (8, 1))),
        ("hours", (JsonNode)"halfClassLevel"));
}
