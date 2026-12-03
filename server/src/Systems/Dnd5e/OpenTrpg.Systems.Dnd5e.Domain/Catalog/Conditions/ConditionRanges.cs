using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class ConditionRanges
{
    public const string KeyField = "key";
    public const string MinField = "min";
    public const string MaxField = "max";
    public const int MaxBound = 999;

    public static ConditionAtomValue Parse(JsonElement element)
    {
        if (element.ValueKind != JsonValueKind.Object
            || element.EnumerateObject().Any(p => p.Name is not (KeyField or MinField or MaxField))
            || !element.TryGetProperty(KeyField, out var key) || !ConditionValues.IsIndex(key))
        {
            return Fail();
        }

        var min = Bound(element, MinField, out var minValid);
        var max = Bound(element, MaxField, out var maxValid);
        if (!minValid || !maxValid || (min is null && max is null) || (min is { } low && max is { } high && low > high))
        {
            return Fail();
        }

        var normalized = new Dictionary<string, object> { [KeyField] = key.GetString()! };
        if (min is { } minimum)
        {
            normalized[MinField] = minimum;
        }

        if (max is { } maximum)
        {
            normalized[MaxField] = maximum;
        }

        return ConditionAtomValue.Ok(normalized);
    }

    public static string Key(JsonElement value) =>
        value.ValueKind == JsonValueKind.Object && value.TryGetProperty(KeyField, out var key) ? ConditionValues.Text(key) : string.Empty;

    public static int? Min(JsonElement value) => Number(value, MinField);

    public static int? Max(JsonElement value) => Number(value, MaxField);

    public static bool Within(JsonElement value, int current) =>
        current >= (Min(value) ?? int.MinValue) && current <= (Max(value) ?? int.MaxValue);

    public static string Describe(JsonElement value, bool negated) =>
        Describe(value, negated, Strings.ConditionTextResourceBetween, Strings.ConditionTextResourceAtLeast, Strings.ConditionTextResourceAtMost);

    public static string Describe(JsonElement value, bool negated, string between, string atLeast, string atMost)
    {
        var text = (Min(value), Max(value)) switch
        {
            ({ } low, { } high) => string.Format(between, Key(value), low, high),
            ({ } low, null) => string.Format(atLeast, Key(value), low),
            (null, var high) => string.Format(atMost, Key(value), high),
        };
        return negated ? string.Format(Strings.ConditionTextNot, text) : text;
    }

    public static JsonNode Schema() => new JsonObject
    {
        ["type"] = "object",
        ["properties"] = new JsonObject
        {
            [KeyField] = ConditionValues.IndexSchema(),
            [MinField] = new JsonObject { ["type"] = "integer", ["minimum"] = 0, ["maximum"] = MaxBound },
            [MaxField] = new JsonObject { ["type"] = "integer", ["minimum"] = 0, ["maximum"] = MaxBound },
        },
        ["required"] = new JsonArray(KeyField),
        ["additionalProperties"] = false,
    };

    private static ConditionAtomValue Fail() => ConditionAtomValue.Fail(string.Format(Strings.ConditionValueRange, MaxBound));

    private static int? Bound(JsonElement element, string field, out bool valid)
    {
        valid = true;
        if (!element.TryGetProperty(field, out var bound) || bound.ValueKind == JsonValueKind.Null)
        {
            return null;
        }

        valid = bound.ValueKind == JsonValueKind.Number && bound.TryGetInt32(out var number) && number is >= 0 and <= MaxBound;
        return valid ? bound.GetInt32() : null;
    }

    private static int? Number(JsonElement value, string field) =>
        value.ValueKind == JsonValueKind.Object && value.TryGetProperty(field, out var number) && number.ValueKind == JsonValueKind.Number && number.TryGetInt32(out var result) ? result : null;
}
