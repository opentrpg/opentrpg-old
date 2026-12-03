namespace OpenTrpg.Core.Domain.Catalog;

public sealed class ContentTexts(IReadOnlyList<string> languages, IReadOnlyDictionary<string, string> sourceLanguages)
{
    public static readonly ContentTexts Originals = new([], new Dictionary<string, string>());

    public IReadOnlyList<string> Languages { get; } = languages;

    public ContentTexts In(IReadOnlyList<string> requested) => new(requested, sourceLanguages);

    public string LanguageOf(string? source) =>
        source is not null && sourceLanguages.TryGetValue(source, out var language) ? language : LocalizedText.DefaultLanguage;

    public TextResolution For(string? source, string? localizedJson) =>
        new(LanguageOf(source), LocalizedText.Parse(localizedJson), Languages);

    public string Name(string? source, string? localizedJson, string name) => For(source, localizedJson).Text("name", name);
}
