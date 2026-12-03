using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static partial class LevelChoiceJson
{
    private static readonly JsonSerializerOptions Options = new(JsonSerializerDefaults.Web);

    public static IReadOnlyList<string>? ParseStringList(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        return Parse<IReadOnlyList<string>>(json, root => root.ValueKind == JsonValueKind.Array ? Strings(root) : null);
    }

    public static OptionPrerequisites ParsePrerequisites(string? json) =>
        Parse(json, root => PrerequisitesOf(root, 0)) ?? OptionPrerequisites.None;

    public static string Serialize<T>(T value) => JsonSerializer.Serialize(value, Options);

    private static T? Parse<T>(string? json, Func<JsonElement, T?> map)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return default;
        }

        try
        {
            using var document = JsonDocument.Parse(json);
            return map(document.RootElement);
        }
        catch (JsonException)
        {
            return default;
        }
    }

    private static JsonElement? Property(JsonElement element, string name)
    {
        foreach (var property in element.EnumerateObject())
        {
            if (string.Equals(property.Name, name, StringComparison.OrdinalIgnoreCase))
            {
                return property.Value.ValueKind == JsonValueKind.Null ? null : property.Value;
            }
        }

        return null;
    }

    private static string? Text(JsonElement? element) =>
        element is { ValueKind: JsonValueKind.String } value && value.GetString()?.Trim() is { Length: > 0 } text ? text : null;

    private static int? Int(JsonElement? element) =>
        element is { ValueKind: JsonValueKind.Number } value && value.TryGetInt32(out var number) ? number : null;

    private static Dictionary<int, int> LevelTable(JsonElement table, Func<JsonElement, int?> value)
    {
        var result = new Dictionary<int, int>();
        foreach (var entry in table.EnumerateObject())
        {
            if (int.TryParse(entry.Name, NumberStyles.None, CultureInfo.InvariantCulture, out var level) && level is >= 1 and <= 20 && value(entry.Value) is { } parsed)
            {
                result[level] = parsed;
            }
        }

        return result;
    }

    internal static JsonObject? Localized(JsonElement element) =>
        element.ValueKind == JsonValueKind.Object && Property(element, "localized") is { ValueKind: JsonValueKind.Object } localized
            ? JsonNode.Parse(localized.GetRawText()) as JsonObject
            : null;

    private static bool Bool(JsonElement? element) => element is { ValueKind: JsonValueKind.True };

    private static RechargeKind? Recharge(JsonElement? element) =>
        Text(element) is { } name && Enum.GetNames<RechargeKind>().Contains(name, StringComparer.Ordinal) ? Enum.Parse<RechargeKind>(name) : null;

    private static T? Named<T>(JsonElement? element)
        where T : struct, Enum =>
        Text(element) is { } name && Enum.GetNames<T>().Contains(name, StringComparer.Ordinal) ? Enum.Parse<T>(name) : null;

    private static GrantUses? Uses(JsonElement? element) =>
        element is { ValueKind: JsonValueKind.Object } uses && Int(Property(uses, "max")) is { } max and >= GrantUses.MinMax and <= GrantUses.MaxMax
            ? new GrantUses(max, Recharge(Property(uses, "recharge")) ?? RechargeKind.LongRest) { RechargeText = Text(Property(uses, "rechargeText")), Regain = Text(Property(uses, "regain")), Localized = Localized(uses) }
            : null;

    private static List<string> Strings(JsonElement array) =>
        array.EnumerateArray()
            .Where(e => e.ValueKind == JsonValueKind.String)
            .Select(e => e.GetString()?.Trim())
            .OfType<string>()
            .Where(s => s.Length > 0)
            .ToList();
}
