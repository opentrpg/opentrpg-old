using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static partial class ConditionAtoms
{
    public const string ArmorKey = "armor";
    public const string ShieldKey = "shield";
    public const string StateKey = "state";
    public const string HasConditionKey = "hasCondition";
    public const string ResourceKey = "resource";
    public const int MaxArmorEntries = 5;

    private static IEnumerable<ConditionAtom> SheetAtoms() =>
    [
        new(ArmorKey, ConditionScope.Sheet)
        {
            Label = () => Strings.ConditionAtomArmor,
            Parse = ParseArmor,
            Evaluate = (v, c) => ArmorEntries(v).Any(e => WearsArmor(e, c.Sheet)),
            Describe = DescribeArmor,
            Schema = ArmorSchema,
            Values = () => ConditionValues.Labels<ArmorWeight>(WeightLabel),
        },
        new(ShieldKey, ConditionScope.Sheet)
        {
            Label = () => Strings.ConditionAtomShield,
            Parse = ConditionValues.Boolean,
            Evaluate = (v, c) => c.Sheet.Shield == ConditionValues.Flag(v),
            Describe = (v, negated) => ConditionValues.Flag(v) != negated ? Strings.ConditionTextShield : Strings.ConditionTextNoShield,
            Schema = ConditionValues.BooleanSchema,
        },
        new(StateKey, ConditionScope.Sheet)
        {
            Label = () => Strings.ConditionAtomState,
            Parse = ConditionValues.Index,
            Evaluate = (v, c) => c.Sheet.States.Contains(ConditionValues.Text(v)),
            Describe = (v, negated) => string.Format(negated ? Strings.ConditionTextNoState : Strings.ConditionTextState, ConditionValues.Text(v)),
            Schema = ConditionValues.IndexSchema,
            References = v => [new ConditionReference(ConditionReferenceKinds.State, ConditionValues.Text(v))],
        },
        new(HasConditionKey, ConditionScope.Sheet)
        {
            Label = () => Strings.ConditionAtomHasCondition,
            Parse = ConditionValues.Index,
            Evaluate = (v, c) => c.Sheet.Conditions.Contains(ConditionValues.Text(v)),
            Describe = (v, negated) => string.Format(negated ? Strings.ConditionTextNoCondition : Strings.ConditionTextCondition, ConditionValues.Text(v)),
            Schema = ConditionValues.IndexSchema,
            References = v => [new ConditionReference(ConditionReferenceKinds.Condition, ConditionValues.Text(v))],
        },
        new(ResourceKey, ConditionScope.Sheet)
        {
            Label = () => Strings.ConditionAtomResource,
            Parse = ConditionRanges.Parse,
            Evaluate = (v, c) => c.Sheet.Resources.TryGetValue(ConditionRanges.Key(v), out var left) && ConditionRanges.Within(v, left),
            Describe = ConditionRanges.Describe,
            Schema = ConditionRanges.Schema,
            References = v => [new ConditionReference(ConditionReferenceKinds.Resource, ConditionRanges.Key(v))],
        },
    ];

    private static ConditionAtomValue ParseArmor(JsonElement element)
    {
        var entries = element.ValueKind == JsonValueKind.Array ? element.EnumerateArray().ToList() : [element];
        var valid = entries.Count is >= 1 and <= MaxArmorEntries
            && entries.All(e => ConditionValues.Named<ArmorWeight>(e).Value is not null || ConditionValues.IsIndex(e))
            && entries.Select(ConditionValues.Text).Distinct(StringComparer.Ordinal).Count() == entries.Count;
        return valid ? ConditionAtomValue.Ok(element) : ConditionAtomValue.Fail(string.Format(Strings.ConditionValueArmor, MaxArmorEntries));
    }

    private static IEnumerable<string> ArmorEntries(JsonElement value) =>
        value.ValueKind == JsonValueKind.Array ? value.EnumerateArray().Select(ConditionValues.Text) : [ConditionValues.Text(value)];

    private static bool WearsArmor(string entry, ConditionSheetFacts sheet) =>
        Enum.GetNames<ArmorWeight>().Contains(entry, StringComparer.Ordinal)
            ? sheet.Armor?.ToString() == entry
            : sheet.ArmorIndex == entry;

    private static string? DescribeArmor(JsonElement value, bool negated)
    {
        var entries = ArmorEntries(value).ToList();
        if (entries is [nameof(ArmorWeight.None)])
        {
            return negated ? Strings.CatalogConditionWearingArmor : Strings.CatalogConditionNoArmor;
        }

        var names = ConditionText.Join(entries.Select(ArmorEntryText).ToList(), Strings.CatalogConjunctionOr);
        return string.Format(negated ? Strings.ConditionTextNotWearing : Strings.ConditionTextWearing, names);
    }

    private static string ArmorEntryText(string entry) => entry switch
    {
        nameof(ArmorWeight.None) => Strings.ConditionTextArmorNone,
        nameof(ArmorWeight.Light) => Strings.ConditionTextArmorLight,
        nameof(ArmorWeight.Medium) => Strings.ConditionTextArmorMedium,
        nameof(ArmorWeight.Heavy) => Strings.ConditionTextArmorHeavy,
        _ => entry,
    };

    private static string WeightLabel(ArmorWeight weight) => weight switch
    {
        ArmorWeight.None => Strings.ConditionValueNoArmor,
        ArmorWeight.Light => Strings.ConditionValueLight,
        ArmorWeight.Medium => Strings.ConditionValueMedium,
        _ => Strings.ConditionValueHeavy,
    };

    private static JsonNode ArmorSchema()
    {
        JsonNode Entry() => new JsonObject
        {
            ["anyOf"] = new JsonArray(ConditionValues.EnumSchema<ArmorWeight>(), ConditionValues.IndexSchema()),
        };
        return new JsonObject
        {
            ["anyOf"] = new JsonArray(
                Entry(),
                new JsonObject { ["type"] = "array", ["minItems"] = 1, ["maxItems"] = MaxArmorEntries, ["uniqueItems"] = true, ["items"] = Entry() }),
        };
    }
}
