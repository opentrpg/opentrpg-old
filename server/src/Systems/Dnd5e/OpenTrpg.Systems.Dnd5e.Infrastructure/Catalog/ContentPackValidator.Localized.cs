using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private static readonly JsonSerializerOptions TextsJson = new(JsonSerializerDefaults.Web)
    {
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    public string Language { get; private set; } = LocalizedText.DefaultLanguage;

    public string LocalizedJson { get; private set; } = LocalizedText.Empty;

    private void PackLanguage(PackJson pack)
    {
        var language = pack.Language?.Trim();
        if (language is null)
        {
            return;
        }

        if (LocalizedText.IsLanguage(language))
        {
            Language = language;
        }
        else
        {
            AddError("language", Strings.PackLanguageCodeInvalid);
        }
    }

    private string Localized<T>(string path, object owner, Dictionary<string, T?>? localized)
        where T : class =>
        LocalizedText.ToJson(LocalizedNode(path.Length == 0 ? "localized" : $"{path}.localized", owner, localized));

    private JsonObject? Nested<T>(string path, object owner, Dictionary<string, T?>? localized)
        where T : class =>
        LocalizedText.ToJson(LocalizedNode($"{path}.localized", owner, localized)) is var json && json != LocalizedText.Empty
            ? JsonNode.Parse(json)!.AsObject()
            : null;

    private JsonObject? LocalizedNode<T>(string path, object owner, Dictionary<string, T?>? localized)
        where T : class
    {
        if (localized is null || localized.Count == 0)
        {
            return null;
        }

        if (localized.Count > LocalizedText.MaxLanguages)
        {
            AddError(path, string.Format(Strings.PackMaxLanguages, LocalizedText.MaxLanguages));
            return null;
        }

        var result = new JsonObject();
        foreach (var (language, texts) in localized)
        {
            var languagePath = $"{path}.{language}";
            if (!LocalizedText.IsLanguage(language))
            {
                AddError(languagePath, Strings.PackLanguageCodeInvalid);
                continue;
            }

            if (language == Language)
            {
                AddError(languagePath, Strings.PackLocalizedOwnLanguage);
                continue;
            }

            if (texts is null)
            {
                continue;
            }

            foreach (var field in TextFieldSpec.Of(typeof(T)))
            {
                if (field.Property.GetValue(texts) is Dictionary<string, string?> map)
                {
                    var keys = owner.GetType().GetProperty(field.Property.Name)?.GetValue(owner) as Dictionary<string, string?>;
                    foreach (var key in map.Keys.Where(k => keys?.ContainsKey(k) != true))
                    {
                        AddError($"{languagePath}.{field.Name}.{key}", Strings.PackLocalizedUnknownKey);
                    }

                    continue;
                }

                if (field.Property.GetValue(texts) is not List<string?> list)
                {
                    continue;
                }

                var original = owner.GetType().GetProperty(field.Property.Name)?.GetValue(owner) as List<string?>;
                if (field.Kind == TextFieldKind.Labels && list.Count != (original?.Count ?? 0))
                {
                    AddError($"{languagePath}.{field.Name}", string.Format(Strings.PackLocalizedLabelCount, original?.Count ?? 0));
                }
                else if (list.Count > MaxParagraphs)
                {
                    AddError($"{languagePath}.{field.Name}", string.Format(Strings.PackMaxEntries, MaxParagraphs));
                }
            }

            result[language] = JsonSerializer.SerializeToNode(texts, TextsJson);
        }

        return result;
    }

    private void CheckLocalizedTexts(PackJson pack)
    {
        var lists = new List<(string List, string Path, string Text, TextFieldKind Field)>();
        foreach (var text in new PackTextWalker().Walk(pack, string.Empty, Language))
        {
            if (text.Language == Language || !LocalizedText.IsLanguage(text.Language))
            {
                continue;
            }

            var value = text.Value.Trim();
            if (value.Length > text.MaxLength)
            {
                AddError(text.Path, string.Format(Strings.PackMaxCharacters, text.MaxLength));
            }
            else if (text.Kind == TextFieldKind.Line && value.IndexOfAny(['\n', '\r']) >= 0)
            {
                AddError(text.Path, Strings.PackSingleLine);
            }

            if (value.Length == 0)
            {
                continue;
            }

            if (text.Kind is TextFieldKind.Paragraphs or TextFieldKind.Labels)
            {
                lists.Add((text.Path[..text.Path.LastIndexOf('[')], text.Path, value, text.Kind));
            }
            else
            {
                CheckText(text.Path, value, KindOf(text.Path, text.Kind));
            }
        }

        foreach (var list in lists.GroupBy(l => l.List, StringComparer.Ordinal))
        {
            CheckTexts(list.Select(l => (l.Path, l.Text)).ToList(), KindOf(list.Key, list.First().Field));
        }
    }
}
