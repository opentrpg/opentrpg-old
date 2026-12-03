using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum TargetRollKind
{
    Save,
    Attack,
}

public enum TargetRollAgainst
{
    Spell,
    Weapon,
    Any,
}

public sealed record TargetRollValue(TargetRollKind Roll, TargetRollAgainst Against, int? Max, ScaledTable<int>? Table)
{
    public const int MaxNatural = 19;

    public int? MaxAt(IFormulaVariables variables) => Max ?? Table?.At(variables, ScaleVariables.ClassLevel)?.Value;

    public Condition Resolved(int max) => Condition.Of(ConditionAtoms.TargetRollKey, new Dictionary<string, object>
    {
        ["roll"] = Roll.ToString(),
        ["against"] = Against.ToString(),
        ["natural"] = new Dictionary<string, int> { ["max"] = max },
    });

    public static TargetRollValue? Of(JsonElement value)
    {
        if (value.ValueKind != JsonValueKind.Object
            || value.EnumerateObject().Any(p => p.Name is not ("roll" or "against" or "natural"))
            || !value.TryGetProperty("roll", out var roll) || ConditionValues.Named<TargetRollKind>(roll).Value is null
            || !value.TryGetProperty("against", out var against) || ConditionValues.Named<TargetRollAgainst>(against).Value is null
            || !value.TryGetProperty("natural", out var natural) || natural.ValueKind != JsonValueKind.Object
            || natural.EnumerateObject().Count() != 1 || !natural.TryGetProperty("max", out var max))
        {
            return null;
        }

        var kind = Enum.Parse<TargetRollKind>(roll.GetString()!);
        var target = Enum.Parse<TargetRollAgainst>(against.GetString()!);
        if (max.ValueKind == JsonValueKind.Number)
        {
            return max.TryGetInt32(out var number) && number is >= 1 and <= MaxNatural ? new(kind, target, number, null) : null;
        }

        return TableOf(max) is { } table ? new(kind, target, null, table) : null;
    }

    private static ScaledTable<int>? TableOf(JsonElement max)
    {
        if (max.ValueKind != JsonValueKind.Object || max.EnumerateObject().Any(p => p.Name is not ("byLevel" or "scale"))
            || !max.TryGetProperty("byLevel", out var byLevel) || byLevel.ValueKind != JsonValueKind.Object)
        {
            return null;
        }

        string? scale = null;
        if (max.TryGetProperty("scale", out var scaleElement))
        {
            scale = scaleElement.ValueKind == JsonValueKind.String ? scaleElement.GetString() : null;
            if (!ScaleVariables.IsValid(scale))
            {
                return null;
            }
        }

        var (low, high) = ScaleVariables.KeyRange(scale);
        var entries = new Dictionary<int, int>();
        foreach (var entry in byLevel.EnumerateObject())
        {
            if (!int.TryParse(entry.Name, NumberStyles.None, CultureInfo.InvariantCulture, out var key) || key < low || key > high
                || entry.Value.ValueKind != JsonValueKind.Number || !entry.Value.TryGetInt32(out var number) || number is < 1 or > MaxNatural)
            {
                return null;
            }

            entries[key] = number;
        }

        return entries.Count is >= 1 and <= 20 ? new ScaledTable<int>(entries, scale) : null;
    }
}

public static partial class ConditionAtoms
{
    public const string TargetRollKey = "targetRoll";

    private static IEnumerable<ConditionAtom> TargetRollAtoms() =>
    [
        new(TargetRollKey, ConditionScope.TargetRoll)
        {
            Label = () => Strings.ConditionAtomTargetRoll,
            Parse = v => TargetRollValue.Of(v) is not null ? ConditionAtomValue.Ok(v) : ConditionAtomValue.Fail(string.Format(Strings.ConditionValueTargetRoll, TargetRollValue.MaxNatural)),
            Evaluate = (_, _) => false,
            Describe = (v, _) => TargetRollValue.Of(v) is { } roll ? DescribeTargetRoll(roll) : null,
            Schema = TargetRollSchema,
        },
    ];

    private static string DescribeTargetRoll(TargetRollValue roll)
    {
        var range = roll.Max switch
        {
            1 => "1",
            { } max => string.Format(CultureInfo.CurrentCulture, Strings.ConditionTextTargetRollRange, max),
            null => Strings.ConditionTextTargetRollTable,
        };
        var kind = roll.Roll == TargetRollKind.Save ? Strings.ConditionTextRollSave : Strings.ConditionTextRollAttack;
        var against = roll.Against switch
        {
            TargetRollAgainst.Spell => Strings.ConditionTextAgainstSpell,
            TargetRollAgainst.Weapon => Strings.ConditionTextAgainstWeapon,
            _ => Strings.ConditionTextAgainstAny,
        };
        return string.Format(CultureInfo.CurrentCulture, Strings.ConditionTextTargetRoll, range, kind, against);
    }

    private static JsonNode TargetRollSchema()
    {
        JsonNode Natural() => new JsonObject { ["type"] = "integer", ["minimum"] = 1, ["maximum"] = TargetRollValue.MaxNatural };
        var table = new JsonObject
        {
            ["type"] = "object",
            ["properties"] = new JsonObject
            {
                ["byLevel"] = new JsonObject { ["type"] = "object", ["minProperties"] = 1, ["maxProperties"] = 20, ["additionalProperties"] = Natural() },
                ["scale"] = new JsonObject { ["type"] = "string" },
            },
            ["required"] = new JsonArray("byLevel"),
            ["additionalProperties"] = false,
        };
        return new JsonObject
        {
            ["type"] = "object",
            ["properties"] = new JsonObject
            {
                ["roll"] = ConditionValues.EnumSchema<TargetRollKind>(),
                ["against"] = ConditionValues.EnumSchema<TargetRollAgainst>(),
                ["natural"] = new JsonObject
                {
                    ["type"] = "object",
                    ["properties"] = new JsonObject { ["max"] = new JsonObject { ["anyOf"] = new JsonArray(Natural(), table) } },
                    ["required"] = new JsonArray("max"),
                    ["additionalProperties"] = false,
                },
            },
            ["required"] = new JsonArray("roll", "against", "natural"),
            ["additionalProperties"] = false,
        };
    }
}
