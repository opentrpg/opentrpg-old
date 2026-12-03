using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private bool TranslationText(string path, TextFieldSpec spec, JsonNode? value, JsonNode? original)
    {
        if (spec.Kind is TextFieldKind.Line or TextFieldKind.Text)
        {
            if (StringOf(value) is not { } text)
            {
                AddError(path, Strings.PackTranslationExpectsText);
                return false;
            }

            TranslatedText(path, spec, text);
            return true;
        }

        if (spec.Kind == TextFieldKind.Map)
        {
            if (value is not JsonObject map || map.Any(e => StringOf(e.Value) is null))
            {
                AddError(path, Strings.PackTranslationExpectsMap);
                return false;
            }

            foreach (var (key, entry) in map)
            {
                if (original is not JsonObject keys || !keys.ContainsKey(key))
                {
                    AddError($"{path}.{key}", Strings.PackLocalizedUnknownKey);
                }
                else
                {
                    TranslatedText($"{path}.{key}", spec, StringOf(entry)!);
                }
            }

            return true;
        }

        if (value is not JsonArray array || array.Any(e => StringOf(e) is null))
        {
            AddError(path, Strings.PackTranslationExpectsList);
            return false;
        }

        var list = array.Select(e => StringOf(e)!).ToList();
        if (spec.Kind == TextFieldKind.Labels && list.Count != ((original as JsonArray)?.Count ?? 0))
        {
            AddError(path, string.Format(Strings.PackLocalizedLabelCount, (original as JsonArray)?.Count ?? 0));
            return false;
        }

        if (list.Count > MaxParagraphs)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, MaxParagraphs));
            return false;
        }

        var entries = list.Select((text, i) => (Path: $"{path}[{i}]", Text: text.Trim())).ToList();
        foreach (var (entryPath, text) in entries)
        {
            TranslatedText(entryPath, spec, text, check: false);
        }

        CheckTexts(entries.Where(e => e.Text.Length > 0).ToList(), KindOf(path, spec.Kind));
        return true;
    }

    private void TranslatedText(string path, TextFieldSpec spec, string text, bool check = true)
    {
        var value = text.Trim();
        if (value.Length > spec.MaxLength)
        {
            AddError(path, string.Format(Strings.PackMaxCharacters, spec.MaxLength));
        }
        else if (spec.Kind == TextFieldKind.Line && value.IndexOfAny(['\n', '\r']) >= 0)
        {
            AddError(path, Strings.PackSingleLine);
        }

        if (check && value.Length > 0)
        {
            CheckText(path, value, KindOf(path, spec.Kind));
        }
    }

    private static string? StringOf(JsonNode? node) =>
        node is JsonValue value && value.TryGetValue<string>(out var text) ? text : null;
}
