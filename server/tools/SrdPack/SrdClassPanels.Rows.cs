using System.Globalization;
using System.Text.Json.Nodes;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdClassPanels
{
    private static JsonObject From(int level, JsonObject row)
    {
        row["minLevel"] = level;
        return row;
    }

    private static JsonObject MaxLevel(int level, JsonObject row)
    {
        row["maxLevel"] = level;
        return row;
    }

    private static JsonObject List(string id, string feature, string icon, string source, string? filter, JsonObject? values = null)
    {
        var row = new JsonObject { ["id"] = id, ["kind"] = "list", ["feature"] = feature, ["icon"] = icon, ["source"] = source };
        if (filter is not null)
        {
            row["filter"] = filter;
        }

        if (values is not null)
        {
            row["values"] = values;
            row["labels"] = LabelsFor(values);
        }

        return row;
    }

    private static JsonObject LabelsFor(JsonObject values)
    {
        var labels = new JsonObject();
        foreach (var (name, _) in values)
        {
            labels[name] = ValueLabels.TryGetValue(name, out var label) ? label : throw new InvalidOperationException($"No label for the panel value '{name}'.");
        }

        return labels;
    }

    private static readonly Dictionary<string, string> ValueLabels = new(StringComparer.Ordinal)
    {
        ["attacks"] = "Attacks",
        ["bonus"] = "Bonus",
        ["count"] = "Number",
        ["cr"] = "Challenge rating",
        ["dc"] = "Save DC",
        ["dice"] = "Extra dice",
        ["fly"] = "Flying forms",
        ["hit-points"] = "Extra hit points",
        ["hours"] = "Duration (hours)",
        ["known"] = "Known",
        ["max-cr"] = "Highest challenge rating",
        ["range"] = "Range (feet)",
        ["speed"] = "Speed bonus (feet)",
        ["spell-level"] = "Spell level",
        ["swim"] = "Swimming forms",
        ["temporary-hit-points"] = "Temporary hit points",
        ["uses"] = "Uses",
    };

    private static JsonObject Counter(string id, string feature, string resource, string icon) =>
        new() { ["id"] = id, ["kind"] = "counter", ["feature"] = feature, ["icon"] = icon, ["resource"] = resource };

    private static JsonObject Note(string id, string feature, string text, JsonObject? values = null)
    {
        var row = new JsonObject { ["id"] = id, ["kind"] = "note", ["feature"] = feature, ["text"] = text };
        if (values is not null)
        {
            row["values"] = values;
            row["labels"] = LabelsFor(values);
        }

        return row;
    }

    private static JsonObject Action(string id, string feature, string label, string? actionKind, string icon, JsonObject? cost, params JsonObject[] effects)
    {
        var row = new JsonObject { ["id"] = id, ["kind"] = "action", ["feature"] = feature };
        if (actionKind is not null)
        {
            row["actionKind"] = actionKind;
        }

        row["icon"] = icon;
        row["label"] = label;
        if (cost is not null)
        {
            row["cost"] = cost;
        }

        if (effects.Length > 0)
        {
            row["effects"] = new JsonArray(effects.Select(e => (JsonNode)e).ToArray());
        }

        return row;
    }

    private static JsonObject Cost(string resource, int amount = 1) => new() { ["resource"] = resource, ["amount"] = amount };

    private static JsonObject State(string key, int rounds) => new() { ["kind"] = "state", ["key"] = key, ["rounds"] = rounds };

    private static JsonObject Values(params (string Name, JsonNode Value)[] values)
    {
        var result = new JsonObject();
        foreach (var (name, value) in values)
        {
            result[name] = value;
        }

        return result;
    }

    private static JsonObject ByLevel(params (int Level, int Value)[] entries)
    {
        var table = new JsonObject();
        foreach (var (level, value) in entries)
        {
            table[level.ToString(CultureInfo.InvariantCulture)] = value;
        }

        return new JsonObject { ["byLevel"] = table };
    }

    private static JsonObject Texts(params (int Level, string Value)[] entries)
    {
        var table = new JsonObject();
        foreach (var (level, value) in entries)
        {
            table[level.ToString(CultureInfo.InvariantCulture)] = value;
        }

        return new JsonObject { ["byLevel"] = table };
    }

    private static JsonObject Table(params (int Level, int Points)[] entries)
    {
        var table = new JsonObject();
        foreach (var (level, points) in entries)
        {
            table[level.ToString(CultureInfo.InvariantCulture)] = points;
        }

        return table;
    }
}
