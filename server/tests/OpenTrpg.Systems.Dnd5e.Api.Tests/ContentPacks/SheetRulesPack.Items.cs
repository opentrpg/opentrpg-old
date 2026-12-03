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

    private static JsonObject DoubleMace() => new()
    {
        ["index"] = I("maza-doble"),
        ["name"] = "Maza doble de ejemplo",
        ["costCp"] = 3000,
        ["weightLb"] = 8,
        ["description"] = new JsonArray("Arma ficticia."),
        ["defaultMode"] = "cabeza",
        ["switchCost"] = "None",
        ["modes"] = new JsonArray(
            Mode("cabeza", "Cabeza", "1d8", new JsonArray("heavy")),
            Mode("mango", "Mango", "1d4", new JsonArray("light"), new JsonObject { ["str"] = 16 })),
    };

    private static JsonObject Mode(string key, string name, string damage, JsonArray properties, JsonObject? requires = null)
    {
        var weapon = new JsonObject { ["category"] = "exotic", ["range"] = "melee", ["damage"] = damage, ["damageType"] = "bludgeoning", ["properties"] = properties };
        if (requires is not null)
        {
            weapon["requires"] = requires;
        }

        return new JsonObject { ["key"] = key, ["name"] = name, ["weapon"] = weapon };
    }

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
