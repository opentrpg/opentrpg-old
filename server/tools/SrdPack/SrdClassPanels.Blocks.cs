using System.Text.Json.Nodes;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdClassPanels
{
    private static JsonObject Boxes(string id, string feature, string resource, params JsonObject[] effects)
    {
        var row = new JsonObject { ["id"] = id, ["kind"] = "boxes", ["feature"] = feature, ["icon"] = "star", ["resource"] = resource };
        if (effects.Length > 0)
        {
            row["effects"] = new JsonArray(effects.Select(e => (JsonNode)e).ToArray());
        }

        return row;
    }

    private static JsonObject StateRow(string id, string feature, string label, string key, string? actionKind, string icon, JsonObject? cost = null, int? rounds = null, string? endsOn = null)
    {
        var row = new JsonObject { ["id"] = id, ["kind"] = "state", ["feature"] = feature };
        if (actionKind is not null)
        {
            row["actionKind"] = actionKind;
        }

        row["icon"] = icon;
        row["label"] = label;
        row["key"] = key;
        if (cost is not null)
        {
            row["cost"] = cost;
        }

        if (rounds is not null)
        {
            row["rounds"] = rounds;
        }

        if (endsOn is not null)
        {
            row["endsOn"] = endsOn;
        }

        return row;
    }

    private static JsonObject Target(string id, string feature, string label, string spell, string dice) => new()
    {
        ["id"] = id, ["kind"] = "target", ["feature"] = feature, ["actionKind"] = "bonus", ["icon"] = "target",
        ["label"] = label, ["key"] = id, ["spell"] = spell, ["dice"] = dice,
    };
}
