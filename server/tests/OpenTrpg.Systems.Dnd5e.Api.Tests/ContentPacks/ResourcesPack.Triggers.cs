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
    ];

    private static JsonObject Trigger(string index, string name, string recharge, string? text = null)
    {
        var resource = new JsonObject { ["key"] = I(index), ["name"] = name, ["max"] = 1, ["recharge"] = recharge };
        if (text is not null)
        {
            resource["rechargeText"] = text;
        }

        return Feature(index, name, "resource", new JsonObject { ["resource"] = resource });
    }
}
