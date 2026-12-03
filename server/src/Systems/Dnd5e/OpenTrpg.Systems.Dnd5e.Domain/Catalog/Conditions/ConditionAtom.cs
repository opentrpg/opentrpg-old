using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum ConditionScope
{
    Sheet,
    Attack,
    Spell,
    TargetRoll,
    SlotSpent,
}

public static class ConditionReferenceKinds
{
    public const string State = "state";
    public const string Condition = "condition";
    public const string Resource = "resource";
    public const string ItemMode = "itemMode";
    public const string Counter = "counter";
}

public sealed record ConditionReference(string Kind, string Key);

public sealed record ConditionValueLabel(string Key, string Label);

public readonly record struct ConditionAtomValue(JsonElement? Value, string? Error)
{
    public static ConditionAtomValue Ok(JsonElement value) => new(value.Clone(), null);

    public static ConditionAtomValue Ok<T>(T value) => new(JsonSerializer.SerializeToElement(value), null);

    public static ConditionAtomValue Fail(string error) => new(null, error);
}

public sealed record ConditionAtom(string Key, ConditionScope Scope)
{
    public required Func<string> Label { get; init; }

    public required Func<JsonElement, ConditionAtomValue> Parse { get; init; }

    public required Func<JsonElement, ConditionContext, bool> Evaluate { get; init; }

    public required Func<JsonElement, bool, string?> Describe { get; init; }

    public required Func<JsonNode> Schema { get; init; }

    public Func<IReadOnlyList<ConditionValueLabel>>? Values { get; init; }

    public Func<JsonElement, IEnumerable<ConditionReference>>? References { get; init; }
}

public static partial class ConditionAtoms
{
    private static readonly Lock Gate = new();
    private static readonly List<ConditionAtom> Registered = [.. AttackAtoms(), .. SheetAtoms(), .. EntityAtoms(), .. TargetRollAtoms(), .. SlotSpentAtoms(), .. CounterAtoms()];

    public static IReadOnlyList<ConditionAtom> All
    {
        get
        {
            lock (Gate)
            {
                return [.. Registered];
            }
        }
    }

    public static bool TryGet(string key, out ConditionAtom atom)
    {
        lock (Gate)
        {
            atom = Registered.Find(a => a.Key == key)!;
            return atom is not null;
        }
    }

    public static void Register(ConditionAtom atom)
    {
        ArgumentNullException.ThrowIfNull(atom);
        lock (Gate)
        {
            if (Condition.Combinators.Contains(atom.Key, StringComparer.Ordinal) || Registered.Exists(a => a.Key == atom.Key))
            {
                throw new InvalidOperationException($"The condition atom '{atom.Key}' is already registered.");
            }

            Registered.Add(atom);
        }
    }
}
