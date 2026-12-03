using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public static partial class ResourcesPack
{
    public const string TideText = "Cuando sube la marea";

    private static JsonNode[] TriggerFeatures() =>
    [
        Trigger("alba", "Alba", "Dawn"),
        Trigger("escena", "Escena", "Scene"),
        Trigger("marea", "Marea", "Custom", TideText),
        Trigger("relevo", "Relevo", "TurnStart", timing: "OutOfTurn", allows: ["OwnAction", "AllyAction"]),
        Trigger("quite", "Quite", "RoundStart", timing: "Reaction"),
    ];

    private static JsonObject Trigger(string index, string name, string recharge, string? text = null, string? timing = null, string[]? allows = null)
    {
        var resource = new JsonObject { ["key"] = I(index), ["name"] = name, ["max"] = 1, ["recharge"] = recharge };
        if (text is not null)
        {
            resource["rechargeText"] = text;
        }

        if (timing is not null)
        {
            resource["timing"] = timing;
        }

        if (allows is not null)
        {
            resource["allows"] = new JsonArray(allows.Select(a => (JsonNode)a).ToArray());
        }

        return Feature(index, name, "resource", new JsonObject { ["resource"] = resource });
    }
}
