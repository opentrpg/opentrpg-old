using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public static partial class SheetRulesPack
{
    private static JsonObject Grenade() => new()
    {
        ["index"] = I("granada"),
        ["name"] = "Granada de ejemplo",
        ["costCp"] = 500,
        ["weightLb"] = 1,
        ["description"] = new JsonArray("Bomba ficticia."),
        ["weapon"] = new JsonObject
        {
            ["category"] = "simple",
            ["range"] = "ranged",
            ["damage"] = "2d6",
            ["damageType"] = "fire",
            ["properties"] = new JsonArray("bomb", "thrown"),
            ["rangeNormal"] = 20,
            ["rangeLong"] = 60,
        },
    };

    private static JsonObject Amulet() => new()
    {
        ["index"] = I("amuleto"),
        ["name"] = "Amuleto de ejemplo",
        ["category"] = "MagicItem",
        ["rarity"] = "Uncommon",
        ["requiresAttunement"] = true,
        ["attunementClasses"] = new JsonArray(I("vigia")),
        ["description"] = new JsonArray("Objeto ficticio."),
        ["modifiers"] = new JsonArray(new JsonObject { ["kind"] = "ArmorClassBonus", ["value"] = 1 }),
    };
}
