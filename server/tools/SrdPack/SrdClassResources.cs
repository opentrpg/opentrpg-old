using System.Text.Json.Nodes;

namespace OpenTrpg.Tools.SrdPack;

internal static class SrdClassResources
{
    private const int Unlimited = 999;

    public static JsonObject? For(string featureIndex) => featureIndex switch
    {
        "rage" => Resource("rage", "Rage", ByLevel((1, 2), (3, 3), (6, 4), (12, 5), (17, 6), (20, Unlimited)), "LongRest"),
        "bardic-inspiration-d6" => WithBardDice(Resource("bardic-inspiration", "Bardic Inspiration",
            new JsonObject { ["formula"] = "mod:cha", ["min"] = 1 }, "LongRest")),
        "channel-divinity-1-rest" => Resource("channel-divinity", "Channel Divinity", ByLevel((2, 1), (6, 2), (18, 3)), "ShortRest"),
        "channel-divinity" => Resource("channel-divinity", "Channel Divinity", 1, "ShortRest"),
        "wild-shape-cr-1-4-or-below-no-flying-or-swim-speed" => Resource("wild-shape", "Wild Shape", ByLevel((2, 2), (20, Unlimited)), "ShortRest"),
        "natural-recovery" => Resource("natural-recovery", "Natural Recovery", 1, "LongRest"),
        "second-wind" => Resource("second-wind", "Second Wind", 1, "ShortRest"),
        "action-surge-1-use" => Resource("action-surge", "Action Surge", ByLevel((2, 1), (17, 2)), "ShortRest"),
        "indomitable-1-use" => Resource("indomitable", "Indomitable", ByLevel((9, 1), (13, 2), (17, 3)), "LongRest"),
        "ki" => Resource("ki", "Ki", "classLevel", "ShortRest"),
        "divine-sense" => Resource("divine-sense", "Divine Sense", "1+mod:cha", "LongRest"),
        "lay-on-hands" => Resource("lay-on-hands", "Lay on Hands", "5*classLevel", "LongRest"),
        "font-of-magic" => PlayerRestore(Resource("sorcery-points", "Sorcery Points", "classLevel", "LongRest")),
        "arcane-recovery" => Resource("arcane-recovery", "Arcane Recovery", 1, "LongRest"),
        _ => null,
    };

    private static JsonObject Resource(string key, string name, JsonNode max, string recharge) =>
        new() { ["key"] = key, ["name"] = name, ["max"] = max, ["recharge"] = recharge };

    private static JsonObject ByLevel(params (int Level, int Max)[] entries)
    {
        var table = new JsonObject();
        foreach (var (level, max) in entries)
        {
            table[level.ToString(System.Globalization.CultureInfo.InvariantCulture)] = max;
        }

        return new JsonObject { ["byLevel"] = table };
    }

    private static JsonObject PlayerRestore(JsonObject resource)
    {
        resource["playerRestore"] = true;
        return resource;
    }

    private static JsonObject WithBardDice(JsonObject resource)
    {
        resource["rechargeByLevel"] = new JsonObject { ["5"] = "ShortRest" };
        resource["dice"] = "1d6";
        resource["diceByLevel"] = new JsonObject { ["5"] = "1d8", ["10"] = "1d10", ["15"] = "1d12" };
        return resource;
    }
}
