using System.Text.Json.Nodes;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdClassPanels
{
    private static JsonArray Ranger() =>
    [
        List("favored-enemy", "favored-enemy-1-type", "eye", "classFeatures", "favored-enemies", Values(("count", ByLevel((1, 1), (6, 2), (14, 3))))),
        List("natural-explorer", "natural-explorer-1-terrain-type", "paw", "classFeatures", "natural-explorer-terrains",
            Values(("count", ByLevel((1, 1), (6, 2), (10, 3))))),
        From(2, Target("hunters-mark", "spellcasting-ranger", "Hunter's Mark", "hunters-mark", "1d6")),
        From(5, Note("extra-attack", "ranger-extra-attack", "Attacks with each Attack action", Values(("attacks", (JsonNode)"2")))),
    ];

    private static JsonArray Hunter() =>
    [
        From(3, List("hunters-prey", "hunters-prey", "sword", "classFeatures", "hunter-3")),
        From(7, List("defensive-tactics", "defensive-tactics", "shield", "classFeatures", "hunter-7")),
        From(11, List("multiattack", "multiattack", "sword", "classFeatures", "hunter-11")),
        From(15, List("superior-hunters-defense", "superior-hunters-defense", "shield", "classFeatures", "hunter-15")),
    ];

    private static JsonArray Rogue() =>
    [
        new JsonObject
        {
            ["id"] = "sneak-attack", ["kind"] = "die", ["feature"] = "sneak-attack", ["icon"] = "dice", ["crit"] = true,
            ["byLevel"] = SneakAttack(),
        },
        StateRow("sneak-attack-used", "sneak-attack", "Used", "sneak-attack-used", null, "dice", endsOn: "turn"),
        From(2, Note("cunning-action", "cunning-action", "Dash, Disengage or Hide as a bonus action")),
        From(5, Note("uncanny-dodge", "uncanny-dodge", "Halve the damage of an attack from an attacker you can see")),
        From(7, Note("evasion", "rogue-evasion", "No damage on a successful Dexterity save, half on a failure")),
    ];

    private static JsonArray Thief() =>
    [
        From(3, Note("fast-hands", "fast-hands", "Sleight of Hand, thieves' tools or Use an Object as a bonus action")),
    ];

    private static JsonObject SneakAttack()
    {
        var table = new JsonObject();
        for (var level = 1; level <= 19; level += 2)
        {
            table[level.ToString(System.Globalization.CultureInfo.InvariantCulture)] = $"{(level + 1) / 2}d6";
        }

        return table;
    }
}
