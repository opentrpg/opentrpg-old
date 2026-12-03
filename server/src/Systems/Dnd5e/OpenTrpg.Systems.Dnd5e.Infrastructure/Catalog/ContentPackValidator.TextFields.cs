using System.Globalization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private string? LocalizedNames(string path, Dictionary<string, string?>? names)
    {
        if (names is null || names.Count == 0)
        {
            return null;
        }

        if (names.Count > CatalogLocalizedNames.MaxLanguages)
        {
            AddError(path, string.Format(Strings.PackMaxLanguages, CatalogLocalizedNames.MaxLanguages));
            return null;
        }

        var result = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var (language, value) in names)
        {
            var entryPath = $"{path}.{language}";
            if (!CatalogLocalizedNames.IsLanguage(language))
            {
                AddError(entryPath, Strings.PackLanguageCodeInvalid);
                continue;
            }

            var text = RequiredText(entryPath, value, CatalogLocalizedNames.NameMaxLength);
            if (text.IndexOfAny(['\n', '\r']) >= 0)
            {
                AddError(entryPath, Strings.PackSingleLine);
            }
            else if (text.Length > 0)
            {
                result[language] = text;
            }
        }

        return CatalogLocalizedNames.ToJson(result);
    }

    private string? Trigger(string path, string? value)
    {
        var text = NullableText(path, value, SpellFlags.TriggerMaxLength);
        if (text is not null && text.IndexOfAny(['\n', '\r']) >= 0)
        {
            AddError(path, Strings.PackSingleLine);
        }

        return text;
    }

    private string OptionalText(string path, string? value, int maxLength, TextKind kind = TextKind.Plain) =>
        NullableText(path, value, maxLength, kind) ?? string.Empty;

    private string? PrerequisitesText(string path, string? value, int maxLength)
    {
        var text = NullableText(path, value, maxLength);
        if (text is null)
        {
            return null;
        }

        var prefix = PrerequisitesTextPrefixes.FirstOrDefault(p => text.StartsWith(p, StringComparison.OrdinalIgnoreCase));
        var clean = prefix is null ? text : text[prefix.Length..].TrimStart();
        return clean.Length == 0 ? null : clean;
    }

    private string? NullableText(string path, string? value, int maxLength, TextKind kind = TextKind.Plain)
    {
        var text = value?.Trim();
        if (string.IsNullOrEmpty(text))
        {
            return null;
        }

        if (text.Length > maxLength)
        {
            AddError(path, string.Format(Strings.PackMaxCharacters, maxLength));
        }

        CheckText(path, text, kind);
        return text;
    }

    private List<string> Paragraphs(string path, List<string?>? value) =>
        TextList(path, value, MaxParagraphs, ParagraphMaxLength, TextKind.Rich);

    private List<string> TextList(string path, List<string?>? value, int maxEntries, int maxLength, TextKind kind = TextKind.Plain)
    {
        if (value is null)
        {
            return [];
        }

        if (value.Count > maxEntries)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, maxEntries));
            return [];
        }

        var entries = new List<(string Path, string Text)>();
        for (var i = 0; i < value.Count; i++)
        {
            var text = value[i]?.Trim();
            if (string.IsNullOrEmpty(text))
            {
                continue;
            }

            if (text.Length > maxLength)
            {
                AddError($"{path}[{i}]", string.Format(Strings.PackMaxCharacters, maxLength));
            }

            entries.Add(($"{path}[{i}]", text));
        }

        CheckTexts(entries, kind);
        return entries.Select(e => e.Text).ToList();
    }

    private int? RequiredInt(string path, int? value, int min, int max)
    {
        if (value is null)
        {
            AddError(path, Strings.PackRequiredField);
            return null;
        }

        return OptionalInt(path, value, min, max);
    }

    private int? OptionalInt(string path, int? value, int min, int max)
    {
        if (value is { } v && (v < min || v > max))
        {
            AddError(path, string.Format(Strings.PackBetween, min, max));
            return null;
        }

        return value;
    }

    private decimal? OptionalDecimal(string path, decimal? value, decimal min, decimal max)
    {
        if (value is { } v && (v < min || v > max))
        {
            AddError(path, string.Format(Strings.PackBetween, min.ToString(CultureInfo.InvariantCulture), max.ToString(CultureInfo.InvariantCulture)));
            return null;
        }

        return value;
    }
}
