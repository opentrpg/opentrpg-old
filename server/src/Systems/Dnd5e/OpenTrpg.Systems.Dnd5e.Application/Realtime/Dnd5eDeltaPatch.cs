using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Realtime;

public static class Dnd5eDeltaPatch
{
    private const string Used = "used";

    public static void Line(JsonObject line, JsonObject delta)
    {
        ArgumentNullException.ThrowIfNull(line);
        ArgumentNullException.ThrowIfNull(delta);
        Replace(line, delta, "version");
        if (line["hitPointsCurrent"] is not null)
        {
            Copy(line, delta, "hitPointsCurrent");
        }
    }

    public static void PartyMember(JsonObject member, JsonObject delta)
    {
        ArgumentNullException.ThrowIfNull(member);
        ArgumentNullException.ThrowIfNull(delta);
        Replace(member, delta, "version");
        Copy(member, delta, "hitPointsCurrent");
        Copy(member, delta, "temporaryHitPoints");
    }

    public static void Detail(JsonObject detail, JsonObject delta)
    {
        ArgumentNullException.ThrowIfNull(detail);
        ArgumentNullException.ThrowIfNull(delta);
        Replace(detail, delta, "version");
        Replace(detail, delta, "updatedAt");
        Copy(detail, delta, "hitPointsCurrent");
        Copy(detail, delta, "temporaryHitPoints");
        foreach (var change in Objects(delta["resources"]))
        {
            Resource(detail, Text(change["id"]), (int)change[Used]!);
        }
    }

    private static void Resource(JsonObject detail, string? id, int used)
    {
        var combat = detail["combat"] as JsonObject;
        foreach (var entry in Objects(detail["resources"]).Concat(Objects(combat?["resources"])).Where(r => Text(r["id"]) == id))
        {
            entry[Used] = used;
        }

        var resources = Objects(detail["resources"]).ToList();
        if (resources.FirstOrDefault(r => Text(r["id"]) == id) is not { } resource)
        {
            return;
        }

        Uses(detail["features"], "index", ResourceSourceKinds.Feature, resources, resource);
        Uses(detail["feats"], "index", ResourceSourceKinds.Feat, resources, resource);
        Uses(combat?["counterActions"], "key", ResourceSourceKinds.CounterAction, resources, resource);
        Panels(combat?["panels"], resources, resource);
        OnceSinceLongRest(combat?["onceSinceLongRest"], resource);
    }

    private static void Uses(JsonNode? elements, string idKey, string kind, List<JsonObject> resources, JsonObject resource)
    {
        foreach (var element in Objects(elements))
        {
            var match = resources.FirstOrDefault(r => Text(r["sourceKind"]) == kind && Text(r["sourceIndex"]) == Text(element[idKey]) && Number(r["max"]) > 0);
            if (element["uses"] is JsonObject uses && ReferenceEquals(match, resource))
            {
                var max = Number(resource["max"]);
                uses["current"] = Math.Clamp(max - Number(resource[Used]), 0, Math.Max(max, 0));
            }
        }
    }

    private static void Panels(JsonNode? panels, List<JsonObject> resources, JsonObject resource)
    {
        JsonObject? Auto(JsonNode? key) => key is null ? null : resources.FirstOrDefault(r => r["isAuto"]?.GetValue<bool>() == true && Text(r["key"]) == Text(key));
        foreach (var row in Objects(panels).SelectMany(p => Objects(p["rows"])))
        {
            if (row["uses"] is JsonObject uses && ReferenceEquals(Auto(row["resource"]), resource))
            {
                uses[Used] = Number(resource[Used]);
            }

            if (row["cost"] is JsonObject cost && row["costUses"] is JsonObject costUses && ReferenceEquals(Auto(cost["resource"]), resource))
            {
                costUses[Used] = Number(resource[Used]);
                row["available"] = Number(resource["max"]) - Number(resource[Used]) >= Number(cost["amount"]);
            }
        }
    }

    private static void OnceSinceLongRest(JsonNode? entries, JsonObject resource)
    {
        if (Text(resource["key"]) is not { } key || Text(resource["recharge"]) != nameof(RechargeKind.LongRest) || Number(resource["max"]) != 1)
        {
            return;
        }

        foreach (var entry in Objects(entries).Where(e => Text(e["key"]) == key))
        {
            entry[Used] = Number(resource[Used]) >= 1;
        }
    }

    private static IEnumerable<JsonObject> Objects(JsonNode? node) => node is JsonArray array ? array.OfType<JsonObject>() : [];

    private static string? Text(JsonNode? node) => node is JsonValue value && value.TryGetValue<string>(out var text) ? text : null;

    private static int Number(JsonNode? node) => node is JsonValue value && value.TryGetValue<int>(out var number) ? number : 0;

    private static void Copy(JsonObject target, JsonObject delta, string key)
    {
        if (delta[key] is { } value)
        {
            target[key] = value.DeepClone();
        }
    }

    private static void Replace(JsonObject target, JsonObject delta, string key)
    {
        if (target.ContainsKey(key))
        {
            Copy(target, delta, key);
        }
    }
}
