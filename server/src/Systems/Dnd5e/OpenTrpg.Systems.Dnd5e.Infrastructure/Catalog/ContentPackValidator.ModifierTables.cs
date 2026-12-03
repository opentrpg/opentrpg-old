using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private (SortedDictionary<string, int> Entries, string? Scale)? ModifierTable(string path, JsonElement value, ItemModifierKind kind)
    {
        if (kind is ItemModifierKind.AbilityBonus or ItemModifierKind.AbilitySet or ItemModifierKind.AbilityMax
            or ItemModifierKind.HitDiceRecovery or ItemModifierKind.MartialArts or ItemModifierKind.DamageResistance)
        {
            AddError(path, Strings.PackModifierTableNotAllowed);
            return null;
        }

        var properties = value.EnumerateObject().ToDictionary(p => p.Name, p => p.Value, StringComparer.Ordinal);
        if (properties.Keys.FirstOrDefault(k => k is not ("byLevel" or "scale")) is { } unknown)
        {
            AddError($"{path}.{unknown}", Strings.PackTableFieldUnknown);
            return null;
        }

        var scale = properties.TryGetValue("scale", out var scaleElement)
            ? Scale($"{path}.scale", scaleElement.ValueKind == JsonValueKind.String ? scaleElement.GetString() : string.Empty)
            : null;
        if (!properties.TryGetValue("byLevel", out var byLevel) || byLevel.ValueKind != JsonValueKind.Object)
        {
            AddError($"{path}.byLevel", Strings.PackLevelUsesObject);
            return null;
        }

        if (properties.ContainsKey("scale") && scale is null)
        {
            return null;
        }

        var entries = byLevel.EnumerateObject().ToDictionary(
            p => p.Name,
            p => (string?)(p.Value.ValueKind == JsonValueKind.Number ? p.Value.GetRawText() : null),
            StringComparer.Ordinal);
        var table = LevelTable($"{path}.byLevel", entries, (entryPath, text) =>
        {
            if (int.TryParse(text, System.Globalization.NumberStyles.AllowLeadingSign, System.Globalization.CultureInfo.InvariantCulture, out var number))
            {
                return (int?)number;
            }

            AddError(entryPath, Strings.PackIntegerOrFormula);
            return null;
        }, scale);
        return table is null ? null : (new SortedDictionary<string, int>(table.ToDictionary(e => e.Key, e => e.Value!.Value), table.Comparer), scale);
    }

    private bool ModifierTarget(string path, ItemModifierKind kind, string? rawTarget, int? value, out string? target)
    {
        if (!ItemModifier.IsItemKind(kind))
        {
            return CharacterRuleModifier(path, kind, rawTarget, value, out target);
        }

        target = null;
        var candidate = new ItemModifier(kind, rawTarget, value ?? 0);
        if (candidate.Validate() is { } error)
        {
            AddError(path, error);
            return false;
        }

        target = candidate.Normalize().Target;
        return true;
    }
}
