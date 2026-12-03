using System.Runtime.CompilerServices;
using System.Text.Json;
using System.Text.Json.Nodes;
using Json.Schema;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.DemoSeed;

public class DemoPackTests
{
    public const string PackId = "demo-ecos";

    public const string RenamedInV2 = "demo-ecos-paso-sordo";

    public const string RemovedInV2 = "demo-ecos-campana-rota";

    private static readonly (string Feature, Func<JsonNode, bool> Present)[] Features =
    [
        ("recharge Dawn", p => Any(p, o => Text(o, "recharge") == "Dawn")),
        ("recharge Day", p => Any(p, o => Text(o, "recharge") == "Day")),
        ("recharge Session", p => Any(p, o => Text(o, "recharge") == "Session")),
        ("between-turns timing", p => Any(p, o => Text(o, "timing") == "OutOfTurn")),
        ("between-turns allows", p => Any(p, o => o["allows"] is JsonArray { Count: > 0 })),
        ("formula prof", p => Any(p, o => Text(o, "max") == "prof")),
        ("formula level", p => Any(p, o => Text(o, "max") == "5*level")),
        ("formula score:cha", p => Any(p, o => Text(o, "max")?.Contains("score:cha", StringComparison.Ordinal) == true)),
        ("formula classLevel:<class>", p => Any(p, o => Text(o, "scale")?.StartsWith("classLevel:", StringComparison.Ordinal) == true)),
        ("variable spend", p => Any(p, o => o["spend"] is JsonObject s && s["max"] is not null && s["onMiss"] is not null)),
        ("regain", p => Any(p, o => o["regain"] is not null && o["recharge"] is not null)),
        ("scale table", p => Any(p, o => o["byLevel"] is JsonObject && o["scale"] is not null)),
        ("item uses", p => Items(p, "items").Any(i => i["uses"] is JsonObject)),
        ("upgrade-option uses", p => Any(p, o => o["itemEffects"] is JsonObject e && e["uses"] is JsonObject)),
        ("speed tags", p => Any(p, o => Text(o, "kind") == "Speed" && o["tags"] is JsonArray { Count: > 0 })),
        ("item modes", p => Items(p, "items").Any(i => i["modes"] is JsonArray { Count: >= 2 } && i["defaultMode"] is not null)),
        ("composable conditions", p => Any(p, o => o["condition"] is JsonObject c && c["all"] is JsonArray a && a.Any(e => e?["any"] is JsonArray))),
        ("trigger with targetRoll", p => Any(p, o => o["triggers"] is JsonArray t && t.Any(e => e?["when"]?["targetRoll"] is JsonObject))),
        ("DamageResistance", p => Kind(p, "DamageResistance")),
        ("Sense", p => Kind(p, "Sense")),
        ("AttacksPerAction", p => Kind(p, "AttacksPerAction")),
        ("counter thresholds", p => Any(p, o => o["counters"] is JsonArray c && c.Any(e => e?["thresholds"] is JsonArray { Count: > 1 }))),
        ("counterSources", p => Any(p, o => o["counterSources"] is JsonArray { Count: > 0 })),
        ("counterActions on a feat", p => Items(p, "feats").Any(f => f["counterActions"] is JsonArray { Count: > 0 })),
        ("counterActions on a race trait", p => Items(p, "races").SelectMany(r => Items(r, "traits")).Any(t => t["counterActions"] is JsonArray { Count: > 0 })),
        ("grant groups", p => Any(p, o => o["skills"] is JsonArray g && g.Any(e => e?["key"] is not null && e["fixed"] is not null))),
        ("linkedTo same", p => Any(p, o => Text(o["linkedTo"] as JsonObject, "rule") == "same")),
        ("linkedTo within", p => Any(p, o => Text(o["linkedTo"] as JsonObject, "rule") == "within")),
        ("companion", p => Any(p, o => o["companion"] is JsonObject c && c["creatures"] is not null && c["stats"] is not null && c["growth"] is not null)),
        ("vehicle", p => Entity(p, "vehicle").Any(e => e["seats"] is JsonArray && e["slots"] is JsonArray && e["slotLimits"] is JsonArray && e["changeWindow"] is not null)),
        ("entityUpgrade", p => Any(p, o => o["entityUpgrade"] is JsonObject)),
        ("form", p => Entity(p, "form").Any()),
    ];

    [Fact]
    public async Task The_demo_pack_is_valid_for_the_standalone_validator()
    {
        var validator = await StandalonePackValidator.CreateAsync();
        await using var stream = File.OpenRead(PackPath());

        var errors = await validator.AddAsync(stream);

        Assert.True(errors.Count == 0, string.Join('\n', errors));
    }

    [Fact]
    public void The_demo_pack_follows_the_schema_and_the_format()
    {
        var pack = Pack();
        var schema = JsonSchema.FromText(StandalonePackSchema.Generate());

        Assert.True(schema.Evaluate(JsonDocument.Parse(pack.ToJsonString()).RootElement).IsValid);
        Assert.Equal(1, pack["formatVersion"]!.GetValue<int>());
        Assert.Equal(PackId, Text(pack.AsObject(), "id"));
    }

    [Fact]
    public void The_demo_pack_holds_every_block_three_feature()
    {
        var pack = Pack();

        var missing = Features.Where(f => !f.Present(pack)).Select(f => f.Feature).ToList();

        Assert.True(missing.Count == 0, "Missing: " + string.Join(", ", missing));
    }

    [Fact]
    public void The_demo_pack_holds_the_feats_that_version_two_renames_and_removes()
    {
        var feats = Items(Pack(), "feats").Select(f => Text(f, "index")).ToList();

        Assert.Contains(RenamedInV2, feats);
        Assert.Contains(RemovedInV2, feats);
    }

    private static JsonNode Pack() => JsonNode.Parse(File.ReadAllText(PackPath()))!;

    private static string PackPath() =>
        Path.GetFullPath(Path.Combine(SourceDirectory(), "..", "..", "..", "tools", "DemoSeed", "demo-pack.json"));

    private static string SourceDirectory([CallerFilePath] string path = "") => Path.GetDirectoryName(path)!;

    private static bool Any(JsonNode pack, Func<JsonObject, bool> predicate) => Objects(pack).Any(predicate);

    private static bool Kind(JsonNode pack, string kind) => Any(pack, o => Text(o, "kind") == kind);

    private static IEnumerable<JsonObject> Entity(JsonNode pack, string kind) =>
        Objects(pack).Select(o => o["entity"]).OfType<JsonObject>().Where(e => Text(e, "kind") == kind);

    private static IEnumerable<JsonObject> Items(JsonNode node, string key) => (node[key] as JsonArray ?? []).OfType<JsonObject>();

    private static string? Text(JsonObject? node, string key) =>
        node?[key] is JsonValue value && value.TryGetValue<string>(out var text) ? text : null;

    private static IEnumerable<JsonObject> Objects(JsonNode? node)
    {
        if (node is JsonObject obj)
        {
            yield return obj;
            foreach (var child in obj.Select(p => p.Value).SelectMany(Objects))
            {
                yield return child;
            }
        }
        else if (node is JsonArray array)
        {
            foreach (var child in array.SelectMany(Objects))
            {
                yield return child;
            }
        }
    }
}
