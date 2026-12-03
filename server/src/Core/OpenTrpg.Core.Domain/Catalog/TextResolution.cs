using System.Text.Json;

namespace OpenTrpg.Core.Domain.Catalog;

public sealed class TextResolution(
    string originalLanguage,
    IReadOnlyDictionary<string, IReadOnlyDictionary<string, JsonElement>> localized,
    IReadOnlyList<string> languages)
{
    private readonly Dictionary<string, object?> _originals = new(StringComparer.Ordinal);

    private bool _differs;

    private string? _language;

    public string Language => _language ?? originalLanguage;

    public IReadOnlyDictionary<string, object?>? Original =>
        _differs ? new Dictionary<string, object?> { ["language"] = originalLanguage }.Concat(_originals).ToDictionary() : null;

    public string Text(string field, string original) => NullableText(field, original) ?? original;

    public string? NullableText(string field, string? original)
    {
        var (value, language) = Resolve(field, original is null ? null : e => e.ValueKind == JsonValueKind.String ? e.GetString() : null);
        return Track(field, original, value as string ?? original, language, string.IsNullOrEmpty(original));
    }

    public IReadOnlyList<string> Paragraphs(string field, IReadOnlyList<string> original)
    {
        var (value, language) = Resolve(field, e => e.ValueKind == JsonValueKind.Array
            ? e.EnumerateArray().Where(p => p.ValueKind == JsonValueKind.String).Select(p => p.GetString()!).ToList()
            : null);
        return Track(field, original, value as IReadOnlyList<string> ?? original, language, original.Count == 0)!;
    }

    public IReadOnlyList<string> Labels(string field, IReadOnlyList<string> original) => Paragraphs(field, original);

    private T? Track<T>(string field, T? original, T? resolved, string? language, bool empty)
    {
        if (language is not null)
        {
            _differs = true;
        }

        _language ??= language ?? originalLanguage;
        if (!empty)
        {
            _originals[field] = original;
        }

        return resolved;
    }

    private (object? Value, string? Language) Resolve(string field, Func<JsonElement, object?>? read)
    {
        if (read is null)
        {
            return (null, null);
        }

        foreach (var language in languages)
        {
            if (language == originalLanguage)
            {
                break;
            }

            if (localized.TryGetValue(language, out var texts) && texts.TryGetValue(field, out var element) && read(element) is { } value)
            {
                return (value, language);
            }
        }

        return (null, null);
    }
}
