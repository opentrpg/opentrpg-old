using System.Text.Json;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private string ChoiceModifiers(string path, List<PackChoiceModifierJson?>? modifiers, string? owner = null)
    {
        var result = new List<object>();
        if (modifiers is { Count: > Dnd5eItemLimits.MaxModifiers })
        {
            AddError(path, string.Format(Strings.PackOwnerMaxModifiers, owner ?? Strings.PackOwnerOption, Dnd5eItemLimits.MaxModifiers));
            return "[]";
        }

        ForEach(path, modifiers, (modifierPath, modifier) =>
        {
            if (string.IsNullOrWhiteSpace(modifier.Kind))
            {
                AddError($"{modifierPath}.kind", Strings.PackRequiredField);
                return;
            }

            if (!EnumNames.TryParse<ItemModifierKind>(modifier.Kind.Trim(), out var kind))
            {
                AddError($"{modifierPath}.kind", string.Format(Strings.PackModifierKindUnknown, string.Join(", ", Enum.GetNames<ItemModifierKind>())));
                return;
            }

            var table = modifier.Value is { ValueKind: JsonValueKind.Object } tableJson ? ModifierTable($"{modifierPath}.value", tableJson, kind) : null;
            int? value = null;
            string? formula = null;
            if (modifier.Value is { ValueKind: JsonValueKind.Object } && table is null)
            {
                return;
            }

            if (table is null && !ModifierValue($"{modifierPath}.value", modifier.Value, kind, out value, out formula))
            {
                return;
            }

            string? target = null;
            foreach (var candidateValue in table is null ? [value] : table.Value.Entries.Values.Select(v => (int?)v).ToList())
            {
                if (!ModifierTarget(modifierPath, kind, modifier.Target, candidateValue, out target))
                {
                    return;
                }
            }

            if (!ConditionOf($"{modifierPath}.condition", modifier.Condition, ConditionUseOf(kind, target), out var condition))
            {
                return;
            }

            var entry = new Dictionary<string, object?>
            {
                ["kind"] = kind.ToString(),
                ["target"] = target,
                ["value"] = value,
                ["condition"] = condition,
            };
            if (formula is not null)
            {
                entry["formula"] = formula;
            }

            if (table is { } scaled)
            {
                entry["valueByLevel"] = scaled.Entries;
                entry["valueScale"] = scaled.Scale;
            }

            if (kind == ItemModifierKind.ArmorClassFormula)
            {
                entry["abilities"] = ArmorClassAbilities($"{modifierPath}.abilities", modifier.Abilities);
                entry["allowShield"] = modifier.AllowShield ?? true;
            }
            else if (modifier.Abilities is not null || modifier.AllowShield is not null)
            {
                AddError(modifierPath, Strings.PackAbilitiesOnlyArmorClassFormula);
                return;
            }

            if (modifier.Tags is not null)
            {
                if (kind != ItemModifierKind.Speed)
                {
                    AddError($"{modifierPath}.tags", Strings.PackSpeedTagsOnlySpeed);
                    return;
                }

                entry["tags"] = SpeedTags($"{modifierPath}.tags", modifier.Tags);
            }

            if (kind == ItemModifierKind.MartialArts)
            {
                MartialArts(modifierPath, modifier, entry);
            }
            else if (modifier.DieByLevel is not null || modifier.Weapons is not null || modifier.SimpleMelee is not null || modifier.Scale is not null)
            {
                AddError(modifierPath, Strings.PackMartialArtsFieldsOnly);
                return;
            }

            result.Add(entry);
        });

        return LevelChoiceJson.Serialize(result);
    }

    private bool ModifierValue(string path, JsonElement? element, ItemModifierKind kind, out int? value, out string? formula)
    {
        value = null;
        formula = null;
        switch (element)
        {
            case null or { ValueKind: JsonValueKind.Null or JsonValueKind.Undefined }:
                if (kind is ItemModifierKind.HitDiceRecovery or ItemModifierKind.MartialArts or ItemModifierKind.DamageResistance)
                {
                    return true;
                }

                AddError(path, Strings.PackRequiredField);
                return false;
            case { ValueKind: JsonValueKind.Number } number when number.TryGetInt32(out var integer):
                value = integer;
                return true;
            case { ValueKind: JsonValueKind.String } text:
                var trimmed = text.GetString()?.Trim();
                if (kind is ItemModifierKind.AbilityBonus or ItemModifierKind.AbilitySet or ItemModifierKind.AbilityMax
                    or ItemModifierKind.ArmorClassFormula or ItemModifierKind.CriticalRange or ItemModifierKind.DeathSaveFailures
                    or ItemModifierKind.HitDiceRecovery or ItemModifierKind.MartialArts or ItemModifierKind.SpellSaveAutoFail
                    or ItemModifierKind.DamageResistance or ItemModifierKind.AttacksPerAction)
                {
                    AddError(path, Strings.PackModifierNoFormulas);
                    return false;
                }

                if (FormulaText(path, trimmed ?? string.Empty, ModifierFormulas.For(kind)) is not { } parsed)
                {
                    return false;
                }

                if (ResourceFormulas.HasDice(parsed))
                {
                    AddError(path, Strings.PackFormulaNoDice);
                    return false;
                }

                formula = parsed.Text;
                return true;
            default:
                AddError(path, Strings.PackIntegerOrFormula);
                return false;
        }
    }
}
