using System.Text.Json.Nodes;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdClassPanels
{
    public static JsonArray? For(string classIndex) => classIndex switch
    {
        "barbarian" => Barbarian(),
        "fighter" => Fighter(),
        "monk" => Monk(),
        "paladin" => Paladin(),
        "cleric" => Cleric(),
        "druid" => Druid(),
        "wizard" => Wizard(),
        "sorcerer" => Sorcerer(),
        "warlock" => Warlock(),
        "bard" => Bard(),
        "ranger" => Ranger(),
        "rogue" => Rogue(),
        _ => null,
    };

    public static JsonArray? ForSubclass(string subclassIndex) => subclassIndex switch
    {
        "devotion" => Devotion(),
        "life" => Life(),
        "land" => Land(),
        "evocation" => Evocation(),
        "draconic" => Draconic(),
        "fiend" => Fiend(),
        "lore" => Lore(),
        "hunter" => Hunter(),
        "thief" => Thief(),
        _ => null,
    };

    private static JsonArray Barbarian() =>
    [
        Action("rage", "rage", "Rage", "bonus", "rage", Cost("rage"), RageState()),
        Note("rage-damage", "rage", "Rage damage bonus on Strength melee weapon attacks", Values(("bonus", ByLevel((1, 2), (9, 3), (16, 4))))),
        From(2, Action("reckless-attack", "reckless-attack", "Reckless Attack", null, "sword", null, State("reckless", 1))),
        From(9, Note("brutal-critical", "brutal-critical-1-die", "Extra weapon damage dice on a melee critical hit", Values(("dice", ByLevel((9, 1), (13, 2), (17, 3)))))),
    ];

    private static JsonArray Fighter() =>
    [
        Action("second-wind", "second-wind", "Second Wind", "bonus", "heal", Cost("second-wind"),
            new JsonObject { ["kind"] = "heal", ["expr"] = "1d10+classLevel", ["target"] = "self" }),
        From(2, Counter("action-surge", "action-surge-1-use", "action-surge", "bolt")),
        From(9, Counter("indomitable", "indomitable-1-use", "indomitable", "shield")),
        From(5, Note("extra-attack", "extra-attack-1", "Attacks with each Attack action", Values(("attacks", ByLevel((5, 2), (11, 3), (20, 4)))))),
    ];

    private static JsonArray Monk() =>
    [
        new JsonObject
        {
            ["id"] = "martial-arts", ["kind"] = "die", ["feature"] = "martial-arts", ["icon"] = "fist",
            ["byLevel"] = new JsonObject { ["1"] = "d4", ["5"] = "d6", ["11"] = "d8", ["17"] = "d10" },
            ["bonus"] = "mod:max(str,dex)",
        },
        From(2, Counter("ki", "ki", "ki", "star")),
        From(2, Note("ki-save-dc", "ki", "Ki save DC", Values(("dc", (JsonNode)"8+prof+mod:wis")))),
        From(2, Action("flurry-of-blows", "flurry-of-blows", "Flurry of Blows", "bonus", "fist", Cost("ki"))),
        From(2, Action("patient-defense", "patient-defense", "Patient Defense", "bonus", "shield", Cost("ki"), State("dodging", 1))),
        From(2, Action("step-of-the-wind", "step-of-the-wind", "Step of the Wind", "bonus", "wind", Cost("ki"), State("step-of-the-wind", 1))),
        From(2, Note("unarmored-movement", "unarmored-movement-1", "Speed bonus without armor or shield (feet)",
            Values(("speed", ByLevel((2, 10), (6, 15), (10, 20), (14, 25), (18, 30)))))),
        From(5, Action("stunning-strike", "stunning-strike", "Stunning Strike", null, "star", Cost("ki"))),
    ];

    private static JsonObject RageState()
    {
        var state = State("raging", 10);
        state["modifiers"] = new JsonArray(new JsonObject
        {
            ["kind"] = "damageBonus",
            ["value"] = ByLevel((1, 2), (9, 3), (16, 4)),
            ["condition"] = new JsonObject
            {
                ["all"] = new JsonArray(new JsonObject { ["attackRange"] = "Melee" }, new JsonObject { ["attackAbility"] = "str" }),
            },
        });
        return state;
    }
}
