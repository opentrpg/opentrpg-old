using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Archive;

/// <summary>Strict readers of the archive JSON: a value of the wrong type is an invalid archive, never an exception of another kind.</summary>
public static class ArchiveJson
{
    public static JsonObject Object(JsonObject parent, string name) =>
        parent[name] as JsonObject ?? throw CampaignArchiveErrors.Invalid($"Falta «{name}» o no es un objeto.");

    public static JsonObject? OptionalObject(JsonObject parent, string name) => parent[name] switch
    {
        null => null,
        JsonObject value => value,
        _ => throw CampaignArchiveErrors.Invalid($"«{name}» no es un objeto."),
    };

    /// <summary>The objects of an array (missing = empty).</summary>
    public static IEnumerable<JsonObject> Objects(JsonObject parent, string name) => parent[name] switch
    {
        null => [],
        JsonArray array => array.Select(item => item as JsonObject ?? throw CampaignArchiveErrors.Invalid($"«{name}» contiene algo que no es un objeto.")),
        _ => throw CampaignArchiveErrors.Invalid($"«{name}» no es una lista."),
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
            throw CampaignArchiveErrors.Invalid($"«{name}» no es un texto.");
        }

        if (text.Length > maxLength || text.Contains('\0', StringComparison.Ordinal))
        {
            throw CampaignArchiveErrors.Invalid($"«{name}» es demasiado largo o no es válido.");
        }

        return text;
    }

    public static string String(JsonObject parent, string name, int maxLength) =>
        OptionalString(parent, name, maxLength) ?? throw CampaignArchiveErrors.Invalid($"Falta «{name}».");

    public static Guid Guid(JsonObject parent, string name) =>
        OptionalGuid(parent, name) ?? throw CampaignArchiveErrors.Invalid($"Falta «{name}».");

    public static Guid? OptionalGuid(JsonObject parent, string name)
    {
        var node = parent[name];
        if (node is null)
        {
            return null;
        }

        return node is JsonValue value && value.TryGetValue<string>(out var text) && System.Guid.TryParse(text, out var id)
            ? id
            : throw CampaignArchiveErrors.Invalid($"«{name}» no es un identificador válido.");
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
            : throw CampaignArchiveErrors.Invalid($"«{name}» no es un número entero.");
    }

    public static int? OptionalInt(JsonObject parent, string name)
    {
        var number = OptionalLong(parent, name);
        return number is null ? null : number is >= int.MinValue and <= int.MaxValue ? (int)number : throw CampaignArchiveErrors.Invalid($"«{name}» está fuera de rango.");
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
            _ => throw CampaignArchiveErrors.Invalid($"«{name}» no es verdadero o falso."),
        };
    }

    public static DateTimeOffset? OptionalDate(JsonObject parent, string name)
    {
        var text = OptionalString(parent, name, 64);
        return text is null ? null : DateTimeOffset.TryParse(text, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, out var date)
            ? date.ToUniversalTime()
            : throw CampaignArchiveErrors.Invalid($"«{name}» no es una fecha.");
    }
}
