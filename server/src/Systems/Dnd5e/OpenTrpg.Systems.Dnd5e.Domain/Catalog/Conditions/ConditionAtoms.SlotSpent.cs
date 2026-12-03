using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record SlotSpentValue(int MinLevel)
{
    public const int LowestLevel = 1;
    public const int HighestLevel = 9;

    public static SlotSpentValue? Of(JsonElement value) =>
        value.ValueKind == JsonValueKind.Object
        && value.EnumerateObject().All(p => p.Name == "minLevel")
        && value.TryGetProperty("minLevel", out var min)
        && min.ValueKind == JsonValueKind.Number
        && min.TryGetInt32(out var level)
        && level is >= LowestLevel and <= HighestLevel
            ? new SlotSpentValue(level)
            : null;
}

public static partial class ConditionAtoms
{
    public const string SlotSpentKey = "slotSpent";

    public static IReadOnlyList<string> EventKeys { get; } = [TargetRollKey, SlotSpentKey];

    private static IEnumerable<ConditionAtom> SlotSpentAtoms() =>
    [
        new(SlotSpentKey, ConditionScope.SlotSpent)
        {
            Label = () => Strings.ConditionAtomSlotSpent,
            Parse = v => SlotSpentValue.Of(v) is not null
                ? ConditionAtomValue.Ok(v)
                : ConditionAtomValue.Fail(string.Format(CultureInfo.CurrentCulture, Strings.ConditionValueSlotSpent, SlotSpentValue.LowestLevel, SlotSpentValue.HighestLevel)),
            Evaluate = (_, _) => false,
            Describe = (v, _) => SlotSpentValue.Of(v) is { } spent
                ? string.Format(CultureInfo.CurrentCulture, Strings.ConditionTextSlotSpent, spent.MinLevel)
                : null,
            Schema = () => new JsonObject
            {
                ["type"] = "object",
                ["properties"] = new JsonObject
                {
                    ["minLevel"] = new JsonObject { ["type"] = "integer", ["minimum"] = SlotSpentValue.LowestLevel, ["maximum"] = SlotSpentValue.HighestLevel },
                },
                ["required"] = new JsonArray("minLevel"),
                ["additionalProperties"] = false,
            },
        },
    ];
}
