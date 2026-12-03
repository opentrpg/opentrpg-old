using OpenTrpg.Core.Application.Resources;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Archive;

public static class ArchiveJson
{
    public static JsonObject Object(JsonObject parent, string name) =>
        parent[name] as JsonObject ?? throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldMissingOrNotObject, name));

    public static JsonObject? OptionalObject(JsonObject parent, string name) => parent[name] switch
    {
        null => null,
        JsonObject value => value,
        _ => throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldNotObject, name)),
    };

    public static IEnumerable<JsonObject> Objects(JsonObject parent, string name) => parent[name] switch
    {
        null => [],
        JsonArray array => array.Select(item => item as JsonObject ?? throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldContainsNonObject, name))),
        _ => throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldNotList, name)),
    };

    public static string? OptionalString(JsonObject parent, string name, int maxLength)
    {
        var node = parent[name];
        if (node is null)
        {
            return null;
        }

        if (node is not JsonValue value || !value.TryGetValue<string>(out var text))
        {
            throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldNotText, name));
        }

        if (text.Length > maxLength || text.Contains('\0', StringComparison.Ordinal))
        {
            throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldTooLong, name));
        }

        return text;
    }

    public static string String(JsonObject parent, string name, int maxLength) =>
        OptionalString(parent, name, maxLength) ?? throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldMissing, name));

    public static Guid Guid(JsonObject parent, string name) =>
        OptionalGuid(parent, name) ?? throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldMissing, name));

    public static Guid? OptionalGuid(JsonObject parent, string name)
    {
        var node = parent[name];
        if (node is null)
        {
            return null;
        }

        return node is JsonValue value && value.TryGetValue<string>(out var text) && System.Guid.TryParse(text, out var id)
            ? id
            : throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldNotId, name));
    }

    public static long? OptionalLong(JsonObject parent, string name)
    {
        var node = parent[name];
        if (node is null)
        {
            return null;
        }

        return node is JsonValue value && value.GetValueKind() == JsonValueKind.Number && value.TryGetValue<long>(out var number)
            ? number
            : throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldNotInteger, name));
    }

    public static int? OptionalInt(JsonObject parent, string name)
    {
        var number = OptionalLong(parent, name);
        return number is null ? null : number is >= int.MinValue and <= int.MaxValue ? (int)number : throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldOutOfRange, name));
    }

    public static bool? OptionalBool(JsonObject parent, string name)
    {
        var node = parent[name];
        if (node is null)
        {
            return null;
        }

        return node.GetValueKind() switch
        {
            JsonValueKind.True => true,
            JsonValueKind.False => false,
            _ => throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldNotBool, name)),
        };
    }

    public static DateTimeOffset? OptionalDate(JsonObject parent, string name)
    {
        var text = OptionalString(parent, name, 64);
        return text is null ? null : DateTimeOffset.TryParse(text, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, out var date)
            ? date.ToUniversalTime()
            : throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFieldNotDate, name));
    }
}
