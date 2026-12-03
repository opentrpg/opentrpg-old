using System.Text.Json.Nodes;

namespace OpenTrpg.Tools.SrdPack;

internal static class SrdClassModifiers
{
    public static JsonArray? For(string featureIndex) => featureIndex switch
    {
        "barbarian-unarmored-defense" => [UnarmoredDefense("con", allowShield: true, NoArmor())],
        "monk-unarmored-defense" => [UnarmoredDefense("wis", allowShield: false, new JsonObject { ["all"] = new JsonArray(NoArmor(), new JsonObject { ["shield"] = false }) })],
        "martial-arts" =>
        [
            new JsonObject
            {
                ["kind"] = "MartialArts",
                ["dieByLevel"] = new JsonObject { ["1"] = "d4", ["5"] = "d6", ["11"] = "d8", ["17"] = "d10" },
                ["weapons"] = new JsonArray("shortsword"),
                ["simpleMelee"] = true,
            },
        ],
        _ => null,
    };

    private static JsonObject NoArmor() => new() { ["armor"] = "None" };

    private static JsonObject UnarmoredDefense(string ability, bool allowShield, JsonObject condition) => new()
    {
        ["kind"] = "ArmorClassFormula",
        ["value"] = 10,
        ["abilities"] = new JsonArray("dex", ability),
        ["allowShield"] = allowShield,
        ["condition"] = condition,
    };
}
