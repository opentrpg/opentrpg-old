using System.Text.Encodings.Web;
using System.Text.Json;
using System.Text.RegularExpressions;

namespace OpenTrpg.Core.Domain.Catalog;

/// <summary>
/// Names of a catalog element in the languages of the interface (<c>localizedNames: {"es": "…"}</c> of the content
/// packs, ADR 0013), stored as a JSON object. The original name never changes; the app shows this one and the
/// original attenuated in the detail.
/// </summary>
public static partial class CatalogLocalizedNames
{
    /// <summary>Longest name in one language.</summary>
    public const int NameMaxLength = 100;

    /// <summary>Most languages one element may name.</summary>
    public const int MaxLanguages = 10;

    /// <summary>Whether <paramref name="language"/> is a language code ("es", "es-AR", "pt-BR").</summary>
    public static bool IsLanguage(string language) => LanguagePattern().IsMatch(language);

    /// <summary>The names stored in <paramref name="json"/>; null for none or for a value that is not a JSON object of strings.</summary>
    public static IReadOnlyDictionary<string, string>? Parse(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return null;
        }

        try
        {
            var names = JsonSerializer.Deserialize<Dictionary<string, string>>(json);
            return names is { Count: > 0 } ? names : null;
        }
        catch (JsonException)
        {
            return null;
        }
    }

    /// <summary>
    /// The JSON stored for <paramref name="names"/>; null when there are none. The text stays unescaped so that the
    /// catalog search finds accented names.
    /// </summary>
    public static string? ToJson(IReadOnlyDictionary<string, string>? names) =>
        names is { Count: > 0 }
            ? JsonSerializer.Serialize(names.OrderBy(n => n.Key, StringComparer.Ordinal).ToDictionary(), JsonOptions)
            : null;

    private static readonly JsonSerializerOptions JsonOptions = new() { Encoder = JavaScriptEncoder.UnsafeRelaxedJsonEscaping };

    [GeneratedRegex("^[a-z]{2}(-[A-Z]{2})?$")]
    private static partial Regex LanguagePattern();
}
