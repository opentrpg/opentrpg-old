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
        "extra-attack-1" => [AttacksPerAction(new JsonObject
        {
            ["byLevel"] = new JsonObject { ["5"] = 2, ["11"] = 3, ["20"] = 4 },
            ["scale"] = "classLevel",
        })],
        "barbarian-extra-attack" or "monk-extra-attack" or "paladin-extra-attack" or "ranger-extra-attack" => [AttacksPerAction(2)],
        "aura-of-protection" => [new JsonObject { ["kind"] = "SaveBonus", ["value"] = "max(1,mod:cha)" }],
        _ => null,
    };

    private static JsonObject AttacksPerAction(JsonNode value) => new() { ["kind"] = "AttacksPerAction", ["value"] = value };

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
