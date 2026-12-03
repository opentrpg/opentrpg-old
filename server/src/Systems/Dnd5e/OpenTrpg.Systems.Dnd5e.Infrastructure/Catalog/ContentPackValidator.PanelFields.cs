using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private string? DieText(string path, string? value)
    {
        var text = value?.Trim().ToLowerInvariant() ?? string.Empty;
        var split = Math.Max(text.IndexOf('d', StringComparison.Ordinal), 0);
        var count = split == 0 ? 1 : int.TryParse(text[..split], NumberStyles.None, CultureInfo.InvariantCulture, out var n) ? n : 0;
        if (count is >= 1 and <= 20 && RollOnRest.ParseDie(text[split..]) is { } die)
        {
            return count == 1 ? $"d{die}" : $"{count}d{die}";
        }

        AddError(path, string.Format(Strings.PackDieInvalid, string.Join(", ", RollOnRest.AllowedDice.Select(d => $"d{d}"))));
        return null;
    }

    private string? Closed(string path, string? value, IReadOnlyList<string> allowed, bool required)
    {
        var text = value?.Trim();
        if (string.IsNullOrEmpty(text))
        {
            if (required)
            {
                AddError(path, Strings.PackRequiredField);
            }

            return null;
        }

        if (!allowed.Contains(text, StringComparer.Ordinal))
        {
            AddError(path, string.Format(Strings.PackAllowedValues, string.Join(", ", allowed)));
            return null;
        }

        return text;
    }

    private string? RequiredReference(string path, string? value)
    {
        var reference = Reference(path, value);
        if (reference is null && string.IsNullOrWhiteSpace(value))
        {
            AddError(path, Strings.PackRequiredField);
        }

        return reference;
    }

    private string? Expression(string path, string? value)
    {
        if (value is null)
        {
            return null;
        }

        if (!PanelExpr.IsValid(value))
        {
            AddError(path, Strings.PackExpressionInvalid);
            return null;
        }

        return value.Replace(" ", string.Empty, StringComparison.Ordinal);
    }

    private string? PoolSpend(string path, JsonElement? spend)
    {
        switch (spend)
        {
            case null:
                AddError(path, Strings.PackRequiredField);
                return null;
            case { ValueKind: JsonValueKind.String } text when text.GetString() == "slider":
                return "slider";
            case { ValueKind: JsonValueKind.Number } number when number.TryGetInt32(out var amount) && amount is >= 1 and <= 999:
                return amount.ToString(CultureInfo.InvariantCulture);
            default:
                AddError(path, string.Format(Strings.PackAllowedValues, "slider, 1-999"));
                return null;
        }
    }

    private List<string>? PanelTargets(string path, List<string?>? targets)
    {
        if (targets is not { Count: > 0 })
        {
            AddError(path, Strings.PackRequiredField);
            return null;
        }

        var result = new List<string>();
        ForEachText(path, targets, (entryPath, value) =>
        {
            if (Closed(entryPath, value, PanelKinds.Targets, required: true) is { } target && !result.Contains(target))
            {
                result.Add(target);
            }
        });
        return result;
    }

    private PanelCost? PanelCostOf(string path, PackPanelCostJson? cost)
    {
        if (cost is null)
        {
            return null;
        }

        var resource = RequiredReference($"{path}.resource", cost.Resource);
        var amount = RequiredInt($"{path}.amount", cost.Amount, 1, 20);
        return resource is null || amount is null ? null : new PanelCost(resource, amount.Value);
    }

    private string? Missing(string path)
    {
        AddError(path, Strings.PackRequiredField);
        return null;
    }

    private Dictionary<string, string>? Localized(string path, Dictionary<string, string?>? texts, int maxLength)
    {
        if (texts is null || texts.Count == 0)
        {
            return null;
        }

        var result = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var (language, value) in texts)
        {
            if (!CatalogLocalizedNames.IsLanguage(language))
            {
                AddError($"{path}.{language}", Strings.PackLanguageCodeInvalid);
                continue;
            }

            if (RequiredText($"{path}.{language}", value, maxLength) is { Length: > 0 } text)
            {
                result[language] = text;
            }
        }

        return result.Count == 0 ? null : result;
    }
}
