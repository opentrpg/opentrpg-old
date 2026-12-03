using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

internal static partial class CreationPack
{
    private static JsonArray Items() =>
    [
        new JsonObject
        {
            ["index"] = I("guadana-doble"),
            ["name"] = "Guadaña doble",
            ["costCp"] = 3000,
            ["weightLb"] = 8,
            ["weapon"] = new JsonObject { ["category"] = "exotic", ["range"] = "melee", ["damage"] = "1d10", ["damageType"] = "slashing", ["properties"] = new JsonArray("two-handed") },
        },
        new JsonObject
        {
            ["index"] = I("petardo"),
            ["name"] = "Petardo del vacío",
            ["costCp"] = 500,
            ["weightLb"] = 1,
            ["weapon"] = new JsonObject { ["category"] = "simple", ["range"] = "ranged", ["damage"] = "2d6", ["damageType"] = "fire", ["properties"] = new JsonArray("thrown", "bomb"), ["rangeNormal"] = 20, ["rangeLong"] = 60 },
        },
        new JsonObject
        {
            ["index"] = I("trabuco"),
            ["name"] = "Trabuco de bruma",
            ["costCp"] = 20000,
            ["weightLb"] = 6,
            ["weapon"] = new JsonObject { ["category"] = "exotic", ["range"] = "ranged", ["damage"] = "1d12", ["damageType"] = "piercing", ["properties"] = new JsonArray("loading"), ["rangeNormal"] = 40, ["rangeLong"] = 120 },
            ["firearm"] = new JsonObject { ["reload"] = 1, ["misfire"] = 3 },
        },
        new JsonObject
        {
            ["index"] = I("coraza-de-runas"),
            ["name"] = "Coraza de runas",
            ["costCp"] = 40000,
            ["weightLb"] = 30,
            ["armor"] = new JsonObject { ["category"] = "medium", ["baseAc"] = 15, ["exotic"] = true },
        },
    ];
}
