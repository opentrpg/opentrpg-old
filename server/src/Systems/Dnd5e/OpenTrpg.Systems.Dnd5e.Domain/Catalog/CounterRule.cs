using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum CounterEventKind
{
    DamageTaken,
    DamageDealt,
    DamagePrevented,
}

public sealed record CounterThreshold(int At, int? Until, string? Label, string? ModifiersJson, string? GrantsJson)
{
    public JsonObject? Localized { get; init; }

    public IReadOnlyList<ChoiceModifier> Modifiers => LevelChoiceJson.ParseModifiers(ModifiersJson);

    public OptionGrants Grants => LevelChoiceJson.ParseGrants(GrantsJson);

    public bool AppliesAt(int value) => value >= At && (Until is not { } until || value < until);
}

public sealed record CounterReset(int? IdleRounds, IReadOnlyList<RechargeKind> On)
{
    public static CounterReset None { get; } = new(null, []);
}

public sealed record CounterRule(
    string Key,
    string Name,
    string? Max,
    IReadOnlyList<CounterEventKind> Sources,
    CounterReset Reset,
    IReadOnlyList<CounterThreshold> Thresholds)
{
    public const int MaxValue = 999;
    public const int MaxCounters = 5;
    public const int MaxSources = 4;
    public const int MaxThresholds = 12;
    public const int MaxIdleRounds = 100;
    public const int LabelMaxLength = 60;
    public const int NameMaxLength = 100;

    public JsonObject? Localized { get; init; }

    public string? TextSource { get; init; }
}

public sealed record CounterSourceRule(string Counter, CounterEventKind On);

public sealed record CounterSet(IReadOnlyList<CounterRule> Counters, IReadOnlyList<CounterSourceRule> Sources)
{
    public static CounterSet Empty { get; } = new([], []);

    public IReadOnlyList<CounterActionRule> Actions { get; init; } = [];

    public bool IsEmpty => Counters.Count == 0 && Sources.Count == 0 && Actions.Count == 0;

    public static CounterSet Parse(string? json, string? source)
    {
        var set = Parse(json);
        return set with
        {
            Counters = [.. set.Counters.Select(c => c with { TextSource = source })],
            Actions = [.. set.Actions.Select(a => a with { TextSource = source })],
        };
    }

    public static CounterSet Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return Empty;
        }

        try
        {
            if (JsonNode.Parse(json) is not JsonObject root)
            {
                return Empty;
            }

            var counters = (root["counters"] as JsonArray ?? []).OfType<JsonObject>().Select(Counter).OfType<CounterRule>().ToList();
            var sources = (root["counterSources"] as JsonArray ?? []).OfType<JsonObject>()
                .Select(s => s["counter"]?.GetValue<string>() is { } key && Named<CounterEventKind>(s["on"]) is { } on ? new CounterSourceRule(key, on) : null)
                .OfType<CounterSourceRule>()
                .ToList();
            var actions = (root["counterActions"] as JsonArray ?? []).OfType<JsonObject>().Select(CounterActionRule.FromNode).OfType<CounterActionRule>().ToList();
            return new CounterSet(counters, sources) { Actions = actions };
        }
        catch (Exception error) when (error is JsonException or InvalidOperationException or FormatException)
        {
            return Empty;
        }
    }

    public string ToJson() => new JsonObject
    {
        ["counters"] = new JsonArray([.. Counters.Select(c => (JsonNode)CounterNode(c))]),
        ["counterSources"] = new JsonArray([.. Sources.Select(s => (JsonNode)new JsonObject { ["counter"] = s.Counter, ["on"] = s.On.ToString() })]),
        ["counterActions"] = new JsonArray([.. Actions.Select(a => (JsonNode)a.ToNode())]),
    }.ToJsonString();

    private static JsonObject CounterNode(CounterRule counter)
    {
        var reset = new JsonObject { ["on"] = new JsonArray([.. counter.Reset.On.Select(o => (JsonNode)JsonValue.Create(o.ToString()))]) };
        if (counter.Reset.IdleRounds is { } idle)
        {
            reset["idleRounds"] = idle;
        }

        return new JsonObject
        {
            ["key"] = counter.Key,
            ["name"] = counter.Name,
            ["localized"] = counter.Localized?.DeepClone(),
            ["max"] = counter.Max,
            ["sources"] = new JsonArray([.. counter.Sources.Select(s => (JsonNode)JsonValue.Create(s.ToString()))]),
            ["reset"] = reset,
            ["thresholds"] = new JsonArray([.. counter.Thresholds.Select(t => (JsonNode)new JsonObject
            {
                ["at"] = t.At,
                ["until"] = t.Until,
                ["label"] = t.Label,
                ["modifiers"] = t.ModifiersJson is null ? null : JsonNode.Parse(t.ModifiersJson),
                ["grants"] = t.GrantsJson is null ? null : JsonNode.Parse(t.GrantsJson),
                ["localized"] = t.Localized?.DeepClone(),
            })]),
        };
    }

    private static CounterRule? Counter(JsonObject node)
    {
        if (node["key"]?.GetValue<string>() is not { } key || node["name"]?.GetValue<string>() is not { } name)
        {
            return null;
        }

        var reset = node["reset"] as JsonObject;
        var thresholds = (node["thresholds"] as JsonArray ?? []).OfType<JsonObject>()
            .Select(t => new CounterThreshold(
                t["at"]?.GetValue<int>() ?? 0,
                t["until"]?.GetValue<int>(),
                t["label"]?.GetValue<string>(),
                t["modifiers"]?.ToJsonString(),
                t["grants"]?.ToJsonString())
            {
                Localized = t["localized"]?.DeepClone() as JsonObject,
            })
            .ToList();
        return new CounterRule(
            key,
            name,
            node["max"]?.GetValue<string>(),
            [.. (node["sources"] as JsonArray ?? []).Select(Named<CounterEventKind>).OfType<CounterEventKind>()],
            new CounterReset(reset?["idleRounds"]?.GetValue<int>(), [.. (reset?["on"] as JsonArray ?? []).Select(Named<RechargeKind>).OfType<RechargeKind>()]),
            thresholds)
        {
            Localized = node["localized"]?.DeepClone() as JsonObject,
        };
    }

    private static T? Named<T>(JsonNode? node)
        where T : struct, Enum =>
        node?.GetValue<string>() is { } text && Enum.TryParse<T>(text, out var value) && Enum.IsDefined(value) && value.ToString() == text ? value : null;
}
