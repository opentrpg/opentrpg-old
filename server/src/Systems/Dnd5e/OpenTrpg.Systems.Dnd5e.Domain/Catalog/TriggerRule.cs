using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum TriggerEffectKind
{
    AutoFail,
    AutoSucceed,
    RepeatDamageDice,
    ExtraDamage,
}

public sealed record TriggerEffectRule(TriggerEffectKind Kind, string? Dice = null);

public sealed record TriggerRule(Condition When, IReadOnlyList<TriggerEffectRule> Effects)
{
    public const int MaxTriggers = 5;
    public const int MinEffects = 1;
    public const int MaxEffects = 4;

    public bool Equals(TriggerRule? other) =>
        other is not null && When == other.When && Effects.SequenceEqual(other.Effects);

    public override int GetHashCode() => HashCode.Combine(When, Effects.Count);

    public (Condition Roll, IReadOnlyList<Condition> Others)? Split()
    {
        if (When.Node == ConditionNode.Atom)
        {
            return When.Atom == ConditionAtoms.TargetRollKey ? (When, []) : null;
        }

        if (When.Node != ConditionNode.All)
        {
            return null;
        }

        var rolls = When.Entries.Where(IsRoll).ToList();
        return rolls.Count == 1 && When.Entries.Where(e => !IsRoll(e)).All(e => !e.Atoms().Any(IsRoll))
            ? (rolls[0], [.. When.Entries.Where(e => !IsRoll(e))])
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
        if (effect.Dice is { } dice)
        {
            node["dice"] = dice;
        }

        return node;
    }

    private static bool IsRoll(Condition condition) => condition.Node == ConditionNode.Atom && condition.Atom == ConditionAtoms.TargetRollKey;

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

        var parsed = effects.OfType<JsonObject>()
            .Select(e => Enum.TryParse<TriggerEffectKind>(e["kind"]?.GetValue<string>(), out var kind) && Enum.IsDefined(kind)
                ? new TriggerEffectRule(kind, e["dice"]?.GetValue<string>())
                : null)
            .OfType<TriggerEffectRule>()
            .ToList();
        return parsed.Count == 0 ? null : new TriggerRule(condition, parsed);
    }
}
