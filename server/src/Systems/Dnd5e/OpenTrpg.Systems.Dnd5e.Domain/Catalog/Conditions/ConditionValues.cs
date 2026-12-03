using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static partial class ConditionValues
{
    public const int IndexMaxLength = 100;

    public static ConditionAtomValue Named<T>(JsonElement element)
        where T : struct, Enum =>
        element.ValueKind == JsonValueKind.String && Enum.GetNames<T>().Contains(element.GetString(), StringComparer.Ordinal)
            ? ConditionAtomValue.Ok(element)
            : ConditionAtomValue.Fail(string.Format(Strings.ConditionValueOneOf, string.Join(", ", Enum.GetNames<T>())));

    public static ConditionAtomValue Boolean(JsonElement element) =>
        element.ValueKind is JsonValueKind.True or JsonValueKind.False
            ? ConditionAtomValue.Ok(element)
            : ConditionAtomValue.Fail(Strings.ConditionValueBoolean);

    public static ConditionAtomValue True(JsonElement element) =>
        element.ValueKind == JsonValueKind.True ? ConditionAtomValue.Ok(element) : ConditionAtomValue.Fail(Strings.ConditionValueTrue);

    public static ConditionAtomValue Index(JsonElement element) =>
        IsIndex(element) ? ConditionAtomValue.Ok(element) : ConditionAtomValue.Fail(Strings.ConditionValueIndex);

    public static ConditionAtomValue OneOf(JsonElement element, IReadOnlyList<string> allowed) =>
        element.ValueKind == JsonValueKind.String && allowed.Contains(element.GetString(), StringComparer.Ordinal)
            ? ConditionAtomValue.Ok(element)
            : ConditionAtomValue.Fail(string.Format(Strings.ConditionValueOneOf, string.Join(", ", allowed)));

    public static bool IsIndex(JsonElement element) =>
        element.ValueKind == JsonValueKind.String
        && element.GetString() is { Length: > 0 and <= IndexMaxLength } text
        && IndexPattern().IsMatch(text);

    public static string Text(JsonElement element) => element.ValueKind == JsonValueKind.String ? element.GetString() ?? string.Empty : string.Empty;

    public static bool Is<T>(JsonElement element, T expected)
        where T : struct, Enum => Text(element) == expected.ToString();

    public static bool Flag(JsonElement element) => element.ValueKind == JsonValueKind.True;

    public static IReadOnlyList<ConditionValueLabel> Labels<T>(Func<T, string> label)
        where T : struct, Enum => [.. Enum.GetValues<T>().Select(v => new ConditionValueLabel(v.ToString(), label(v)))];

    public static JsonNode EnumSchema<T>()
        where T : struct, Enum => new JsonObject { ["enum"] = new JsonArray([.. Enum.GetNames<T>().Select(n => (JsonNode)n)]) };

    public static JsonNode BooleanSchema() => new JsonObject { ["type"] = "boolean" };

    public static JsonNode TrueSchema() => new JsonObject { ["const"] = true };

    public static JsonNode IndexSchema() => new JsonObject
    {
        ["type"] = "string",
        ["pattern"] = "^[a-z0-9-]+$",
        ["maxLength"] = IndexMaxLength,
    };

    public static string Lower(string text) => text.ToLower(System.Globalization.CultureInfo.CurrentCulture);

    [GeneratedRegex("^[a-z0-9-]+$")]
    private static partial Regex IndexPattern();
}
