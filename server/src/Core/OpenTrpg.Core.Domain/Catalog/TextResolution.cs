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

    public ResolvedName Named(string field, string original) => ResolvedName.Of(Text(field, original), original);

    public IReadOnlyDictionary<string, string> Map(string field, IReadOnlyDictionary<string, string> original)
    {
        var (value, language) = Resolve(field, e => e.ValueKind == JsonValueKind.Object
            ? e.EnumerateObject().Where(p => p.Value.ValueKind == JsonValueKind.String).ToDictionary(p => p.Name, p => p.Value.GetString()!, StringComparer.Ordinal)
            : null);
        var resolved = value is Dictionary<string, string> texts
            ? original.ToDictionary(o => o.Key, o => texts.GetValueOrDefault(o.Key) ?? o.Value, StringComparer.Ordinal)
            : original;
        return Track(field, original, resolved, language, original.Count == 0)!;
    }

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
