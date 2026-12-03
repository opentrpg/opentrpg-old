using System.Globalization;
using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private object? ResourceMaxObject(string path, JsonElement maxObject)
    {
        var properties = maxObject.EnumerateObject().ToDictionary(p => p.Name, p => p.Value, StringComparer.OrdinalIgnoreCase);
        if (properties.Keys.FirstOrDefault(k => !k.Equals("formula", StringComparison.OrdinalIgnoreCase) && !k.Equals("min", StringComparison.OrdinalIgnoreCase) && !k.Equals("byLevel", StringComparison.OrdinalIgnoreCase) && !k.Equals("scale", StringComparison.OrdinalIgnoreCase)) is { } unknown)
        {
            AddError($"{path}.{unknown}", Strings.PackMaxFieldUnknown);
            return null;
        }

        string? scale = null;
        if (properties.TryGetValue("scale", out var scaleElement))
        {
            scale = Scale($"{path}.scale", scaleElement.ValueKind == JsonValueKind.String ? scaleElement.GetString() : string.Empty);
            if (scale is null)
            {
                return null;
            }

            if (!properties.ContainsKey("byLevel"))
            {
                AddError($"{path}.scale", Strings.PackScaleNeedsTable);
                return null;
            }
        }

        SortedDictionary<string, int?>? table = null;
        if (properties.TryGetValue("byLevel", out var byLevel))
        {
            if (byLevel.ValueKind != JsonValueKind.Object)
            {
                AddError($"{path}.byLevel", Strings.PackLevelUsesObject);
                return null;
            }

            var entries = byLevel.EnumerateObject().ToDictionary(
                p => p.Name,
                p => (string?)(p.Value.ValueKind == JsonValueKind.Number ? p.Value.GetRawText() : null),
                StringComparer.Ordinal);
            table = LevelTable($"{path}.byLevel", entries, (entryPath, text) =>
            {
                if (int.TryParse(text, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out var uses)
                    && uses is >= 0 and <= CharacterResource.MaxUses)
                {
                    return uses;
                }

                AddError(entryPath, string.Format(Strings.PackIntegerRange0ToMax, CharacterResource.MaxUses));
                return (int?)null;
            }, scale);
            if (table is null)
            {
                return null;
            }

            if (!properties.ContainsKey("formula"))
            {
                if (properties.ContainsKey("min"))
                {
                    AddError($"{path}.min", Strings.PackMinNeedsFormula);
                    return null;
                }

                return scale is null ? new { byLevel = table } : new { byLevel = table, scale };
            }
        }

        var min = table is null ? 1 : 0;
        if (properties.TryGetValue("min", out var minElement))
        {
            if (minElement.ValueKind != JsonValueKind.Number || !minElement.TryGetInt32(out min) || min is < 0 or > CharacterResource.MaxUses)
            {
                AddError($"{path}.min", string.Format(Strings.PackIntegerRange0ToMax, CharacterResource.MaxUses));
                return null;
            }
        }

        if (!properties.TryGetValue("formula", out var formulaElement) || formulaElement.ValueKind != JsonValueKind.String
            || formulaElement.GetString()?.Trim() is not { Length: > 0 } formula)
        {
            AddError($"{path}.formula", Strings.PackRequiredField);
            return null;
        }

        if (!ResourceMaxFormula($"{path}.formula", formula, table is null ? min : 0))
        {
            return null;
        }

        return table is null ? new { formula, min } : scale is null ? new { formula, min, byLevel = table } : (object)new { formula, min, byLevel = table, scale };
    }

    private SortedDictionary<string, T>? LevelTable<T>(string path, Dictionary<string, string?> table, Func<string, string?, T?> parse, string? scale = null)
    {
        var (minKey, maxKey) = ScaleVariables.KeyRange(scale);
        if (table.Count == 0)
        {
            AddError(path, Strings.PackAtLeastOneEntry);
            return null;
        }

        var result = new SortedDictionary<string, T>(Comparer<string>.Create((a, b) => int.Parse(a, System.Globalization.CultureInfo.InvariantCulture).CompareTo(int.Parse(b, System.Globalization.CultureInfo.InvariantCulture))));
        var valid = true;
        foreach (var (levelText, value) in table)
        {
            var entryPath = $"{path}.{levelText}";
            if (!int.TryParse(levelText, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out var level) || level < minKey || level > maxKey)
            {
                AddError(entryPath, ScaleVariables.IsLevel(scale) ? Strings.PackKeyMustBeClassLevel : string.Format(Strings.PackKeyOutOfRange, minKey, maxKey));
                valid = false;
                continue;
            }

            if (parse(entryPath, value) is { } parsed)
            {
                result[level.ToString(System.Globalization.CultureInfo.InvariantCulture)] = parsed;
            }
            else
            {
                valid = false;
            }
        }

        return valid ? result : null;
    }

    private Dictionary<int, int>? KnownTable(string path, Dictionary<string, int?>? table, int max)
    {
        var result = new Dictionary<int, int>();
        var valid = true;
        foreach (var (key, value) in table ?? [])
        {
            if (!int.TryParse(key, NumberStyles.None, CultureInfo.InvariantCulture, out var level) || level is < 1 or > 20)
            {
                AddError($"{path}.{key}", Strings.PackKeyMustBeClassLevel);
                valid = false;
            }
            else if (RequiredInt($"{path}.{key}", value, 0, max) is { } count)
            {
                result[level] = count;
            }
            else
            {
                valid = false;
            }
        }

        return valid ? result : null;
    }
}
