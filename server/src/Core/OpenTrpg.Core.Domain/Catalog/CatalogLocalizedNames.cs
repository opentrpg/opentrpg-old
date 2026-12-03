using System.Text.Encodings.Web;
using System.Text.Json;
using System.Text.RegularExpressions;

namespace OpenTrpg.Core.Domain.Catalog;

public static partial class CatalogLocalizedNames
{
    public const int NameMaxLength = 100;

    public const int MaxLanguages = 10;

    public static bool IsLanguage(string language) => LanguagePattern().IsMatch(language);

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

    public static string? ToJson(IReadOnlyDictionary<string, string>? names) =>
        names is { Count: > 0 }
            ? JsonSerializer.Serialize(names.OrderBy(n => n.Key, StringComparer.Ordinal).ToDictionary(), JsonOptions)
            : null;

    private static readonly JsonSerializerOptions JsonOptions = new() { Encoder = JavaScriptEncoder.UnsafeRelaxedJsonEscaping };

    [GeneratedRegex("^[a-z]{2}(-[A-Z]{2})?$")]
    private static partial Regex LanguagePattern();
}
