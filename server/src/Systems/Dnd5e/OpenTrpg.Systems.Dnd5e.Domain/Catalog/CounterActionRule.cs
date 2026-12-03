using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum CounterActionTiming
{
    Action,
    BonusAction,
    Reaction,
    Free,
}

public sealed record CounterActionUses(string Max, RechargeKind Recharge)
{
    public string? RechargeText { get; init; }

    public string? Regain { get; init; }

    public JsonObject? Localized { get; init; }
}

public sealed record CounterActionRule(string Key, string Name, string Counter, string Add)
{
    public const int MaxActions = 5;
    public const int NameMaxLength = 100;
    public const string ResourcePrefix = "counterAction";

    public CounterActionTiming? Timing { get; init; }

    public CounterActionUses? Uses { get; init; }

    public JsonObject? Localized { get; init; }

    public string? TextSource { get; init; }

    public static FormulaVocabulary Vocabulary { get; } = FormulaVocabulary.Character.WithKeyed(FormulaScope.Unscoped, ResourceFormulas.CounterPrefix);

    public string ResourceKey => $"{ResourcePrefix}.{Key}" is var key && key.Length > Characters.Dnd5eCharacter.IndexMaxLength
        ? key[..Characters.Dnd5eCharacter.IndexMaxLength]
        : key;

    public static Formula? Parse(string? text) => text is null ? null : Formula.Parse(text, Vocabulary).Formula;

    internal static CounterActionRule? FromNode(JsonObject node)
    {
        if (node["key"]?.GetValue<string>() is not { } key
            || node["name"]?.GetValue<string>() is not { } name
            || node["counter"]?.GetValue<string>() is not { } counter
            || node["add"]?.GetValue<string>() is not { } add)
        {
            return null;
        }

        CounterActionUses? uses = null;
        if (node["uses"] is JsonObject usesNode && usesNode["max"]?.GetValue<string>() is { } max
            && Enum.TryParse<RechargeKind>(usesNode["recharge"]?.GetValue<string>(), out var recharge))
        {
            uses = new CounterActionUses(max, recharge)
            {
                RechargeText = usesNode["rechargeText"]?.GetValue<string>(),
                Regain = usesNode["regain"]?.GetValue<string>(),
                Localized = usesNode["localized"]?.DeepClone() as JsonObject,
            };
        }

        return new CounterActionRule(key, name, counter, add)
        {
            Timing = Enum.TryParse<CounterActionTiming>(node["timing"]?.GetValue<string>(), out var timing) ? timing : null,
            Uses = uses,
            Localized = node["localized"]?.DeepClone() as JsonObject,
        };
    }

    internal JsonObject ToNode()
    {
        var node = new JsonObject { ["key"] = Key, ["name"] = Name, ["counter"] = Counter, ["add"] = Add };
        if (Timing is { } timing)
        {
            node["timing"] = timing.ToString();
        }

        if (Uses is { } uses)
        {
            var usesNode = new JsonObject { ["max"] = uses.Max, ["recharge"] = uses.Recharge.ToString() };
            if (uses.RechargeText is { } text)
            {
                usesNode["rechargeText"] = text;
            }

            if (uses.Regain is { } regain)
            {
                usesNode["regain"] = regain;
            }

            if (uses.Localized is { } usesLocalized)
            {
                usesNode["localized"] = usesLocalized.DeepClone();
            }

            node["uses"] = usesNode;
        }

        if (Localized is { } localized)
        {
            node["localized"] = localized.DeepClone();
        }

        return node;
    }
}
