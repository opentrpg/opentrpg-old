using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum TriggerEffectKind
{
    AutoFail,
    AutoSucceed,
    RepeatDamageDice,
    ExtraDamage,
    RollTable,
    RestoreResource,
}

public sealed record TriggerEffectRule(TriggerEffectKind Kind, string? Dice = null)
{
    public const int MinAmount = 1;
    public const int MaxAmount = 20;

    public string? Table { get; init; }

    public string? Expr { get; init; }

    public PanelCompare? Compare { get; init; }

    public string? Resource { get; init; }

    public int? Amount { get; init; }
}

public sealed record TriggerRule(Condition When, IReadOnlyList<TriggerEffectRule> Effects)
{
    public const int MaxTriggers = 5;
    public const int MinEffects = 1;
    public const int MaxEffects = 4;

    public bool Equals(TriggerRule? other) =>
        other is not null && When == other.When && Effects.SequenceEqual(other.Effects);

    public override int GetHashCode() => HashCode.Combine(When, Effects.Count);

    public (Condition Event, IReadOnlyList<Condition> Others)? Split()
    {
        if (When.Node == ConditionNode.Atom)
        {
            return IsEvent(When) ? (When, []) : null;
        }

        if (When.Node != ConditionNode.All)
        {
            return null;
        }

        var events = When.Entries.Where(IsEvent).ToList();
        return events.Count == 1 && When.Entries.Where(e => !IsEvent(e)).All(e => !e.Atoms().Any(IsEvent))
            ? (events[0], [.. When.Entries.Where(e => !IsEvent(e))])
            : null;
    }

    public static IReadOnlyList<TriggerRule> ParseList(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return [];
        }

        try
        {
            return JsonNode.Parse(json) is JsonArray array ? [.. array.Select(Parse).OfType<TriggerRule>()] : [];
        }
        catch (JsonException)
        {
            return [];
        }
    }

    public static string ToJson(IEnumerable<TriggerRule> rules) =>
        new JsonArray([.. rules.Select(r => (JsonNode)new JsonObject
        {
            ["when"] = JsonNode.Parse(r.When.ToJson()),
            ["effects"] = new JsonArray([.. r.Effects.Select(e => (JsonNode)Effect(e))]),
        })]).ToJsonString();

    private static JsonObject Effect(TriggerEffectRule effect)
    {
        var node = new JsonObject { ["kind"] = effect.Kind.ToString() };
        node["dice"] = effect.Dice;
        node["table"] = effect.Table;
        node["expr"] = effect.Expr;
        node["compare"] = effect.Compare is { } compare ? new JsonObject { ["op"] = compare.Op, ["value"] = compare.Value } : null;
        node["resource"] = effect.Resource;
        node["amount"] = effect.Amount;
        foreach (var empty in node.Where(p => p.Value is null).Select(p => p.Key).ToList())
        {
            node.Remove(empty);
        }

        return node;
    }

    private static bool IsEvent(Condition condition) =>
        condition.Node == ConditionNode.Atom && ConditionAtoms.EventKeys.Contains(condition.Atom!, StringComparer.Ordinal);

    private static TriggerEffectRule? EffectOf(JsonObject effect) =>
        Enum.TryParse<TriggerEffectKind>(effect["kind"]?.GetValue<string>(), out var kind) && Enum.IsDefined(kind)
            ? new TriggerEffectRule(kind, effect["dice"]?.GetValue<string>())
            {
                Table = effect["table"]?.GetValue<string>(),
                Expr = effect["expr"]?.GetValue<string>(),
                Compare = effect["compare"] is JsonObject compare && compare["op"]?.GetValue<string>() is { } op && compare["value"]?.GetValue<string>() is { } value
                    ? new PanelCompare(op, value)
                    : null,
                Resource = effect["resource"]?.GetValue<string>(),
                Amount = effect["amount"]?.GetValue<int>(),
            }
            : null;

    private static TriggerRule? Parse(JsonNode? node)
    {
        if (node is not JsonObject entry || entry["when"] is not JsonObject when || entry["effects"] is not JsonArray effects)
        {
            return null;
        }

        using var document = JsonDocument.Parse(when.ToJsonString());
        if (ConditionParser.TryParse(document.RootElement) is not { } condition)
        {
            return null;
        }

        var parsed = effects.OfType<JsonObject>().Select(EffectOf).OfType<TriggerEffectRule>().ToList();
        return parsed.Count == 0 ? null : new TriggerRule(condition, parsed);
    }
}
