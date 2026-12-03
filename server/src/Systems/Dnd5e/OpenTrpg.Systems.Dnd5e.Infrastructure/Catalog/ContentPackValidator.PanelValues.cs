using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private const int PanelMaxModifiers = 5;

    private Dictionary<string, PanelValue>? PanelValues(string path, Dictionary<string, JsonElement>? values)
    {
        if (values is null)
        {
            return null;
        }

        if (values.Count > PanelMaxValues)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, PanelMaxValues));
            return null;
        }

        var result = new Dictionary<string, PanelValue>(StringComparer.Ordinal);
        foreach (var (name, value) in values)
        {
            var entryPath = $"{path}.{name}";
            if (!IndexPattern().IsMatch(name) || name.Length > IndexMaxLength)
            {
                AddError(entryPath, string.Format(Strings.PackIndexInvalid, IndexMaxLength));
            }
            else if (PanelValueOf(entryPath, value) is { } parsed)
            {
                result[name] = parsed;
            }
        }

        return result.Count == 0 ? null : result;
    }

    private PanelValue? PanelValueOf(string path, JsonElement value)
    {
        if (value.ValueKind == JsonValueKind.String)
        {
            return Expression(path, value.GetString()) is { } expr ? new PanelValue(null, expr) : null;
        }

        if (value.ValueKind == JsonValueKind.Object && value.TryGetProperty("byLevel", out var table) && table.ValueKind == JsonValueKind.Object)
        {
            var scale = value.TryGetProperty("scale", out var scaleJson) ? Scale($"{path}.scale", scaleJson.ValueKind == JsonValueKind.String ? scaleJson.GetString() : string.Empty) : null;
            if (value.TryGetProperty("scale", out _) && scale is null)
            {
                return null;
            }

            var levels = table.EnumerateObject().ToDictionary(p => p.Name, p => (string?)(p.Value.ValueKind == JsonValueKind.Number ? p.Value.GetRawText() : p.Value.GetString()));
            return LevelTable($"{path}.byLevel", levels, (levelPath, text) => text is { Length: > 0 and <= ShortTextMaxLength } ? text : Missing(levelPath), scale) is { Count: > 0 } parsed
                ? new PanelValue(parsed.ToDictionary(e => int.Parse(e.Key, CultureInfo.InvariantCulture), e => e.Value), null) { Scale = scale }
                : null;
        }

        AddError(path, Strings.PackPanelValueInvalid);
        return null;
    }

    private PanelRow WithLabels(string path, PackPanelRowJson row, PanelRow parsed)
    {
        var labels = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var name in parsed.Values?.Keys ?? [])
        {
            if (RequiredText($"{path}.labels.{name}", row.Labels?.GetValueOrDefault(name), PanelLabelMaxLength) is { Length: > 0 } label)
            {
                labels[name] = label;
            }
        }

        foreach (var extra in (row.Labels?.Keys ?? Enumerable.Empty<string>()).Where(k => parsed.Values?.ContainsKey(k) != true))
        {
            AddError($"{path}.labels.{extra}", Strings.PackPanelLabelWithoutValue);
        }

        var localized = new Dictionary<string, IReadOnlyDictionary<string, string>>(StringComparer.Ordinal);
        foreach (var (language, names) in row.LocalizedLabels ?? [])
        {
            var languagePath = $"{path}.localizedLabels.{language}";
            if (!CatalogLocalizedNames.IsLanguage(language))
            {
                AddError(languagePath, Strings.PackLanguageCodeInvalid);
                continue;
            }

            var texts = new Dictionary<string, string>(StringComparer.Ordinal);
            foreach (var (name, text) in names ?? [])
            {
                if (!labels.ContainsKey(name))
                {
                    AddError($"{languagePath}.{name}", Strings.PackPanelLabelWithoutValue);
                }
                else if (RequiredText($"{languagePath}.{name}", text, PanelLabelMaxLength) is { Length: > 0 } label)
                {
                    texts[name] = label;
                }
            }

            if (texts.Count > 0)
            {
                localized[language] = texts;
            }
        }

        return parsed with { Labels = labels.Count == 0 ? null : labels, LocalizedLabels = localized.Count == 0 ? null : localized };
    }

    private List<PanelStateModifier>? StateModifiers(string path, List<PackPanelStateModifierJson?>? modifiers)
    {
        if (modifiers is null)
        {
            return null;
        }

        if (modifiers.Count > PanelMaxModifiers)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, PanelMaxModifiers));
            return null;
        }

        var result = new List<PanelStateModifier>();
        ForEach(path, modifiers, (modifierPath, modifier) =>
        {
            var kind = Closed($"{modifierPath}.kind", modifier.Kind, PanelStateModifier.Kinds, required: true);
            var conditionValid = ConditionOf($"{modifierPath}.condition", modifier.Condition, ConditionUse.Attack, out var condition);
            PanelValue? value = null;
            if (modifier.Value is { } raw)
            {
                value = PanelValueOf($"{modifierPath}.value", raw);
            }
            else
            {
                AddError($"{modifierPath}.value", Strings.PackRequiredField);
            }

            if (kind is not null && value is not null && conditionValid)
            {
                result.Add(new PanelStateModifier(kind, value, condition));
            }
        });
        return result;
    }
}
