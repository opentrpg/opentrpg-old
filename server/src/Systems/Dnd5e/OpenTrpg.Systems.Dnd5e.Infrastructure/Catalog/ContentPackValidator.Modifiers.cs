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

            if (!ModifierValue($"{modifierPath}.value", modifier.Value, kind, out var value, out var formula))
            {
                return;
            }

            string? target;
            if (ItemModifier.IsItemKind(kind))
            {
                var candidate = new ItemModifier(kind, modifier.Target, value ?? 0);
                if (candidate.Validate() is { } error)
                {
                    AddError(modifierPath, error);
                    return;
                }

                target = candidate.Normalize().Target;
            }
            else if (!CharacterRuleModifier(modifierPath, kind, modifier.Target, value, out target))
            {
                return;
            }

            var condition = NullableText($"{modifierPath}.condition", modifier.Condition, ShortTextMaxLength);
            if (!ModifierConditions.IsValid(condition))
            {
                AddError($"{modifierPath}.condition", string.Format(Strings.PackConditionUnknown, string.Join(", ", ModifierConditions.All)));
                return;
            }

            if (condition is not null && ConditionsOf(kind, target) is { } allowed && !allowed.Contains(condition, StringComparer.Ordinal))
            {
                AddError($"{modifierPath}.condition", allowed.Count == 0
                    ? Strings.PackModifierNoCondition
                    : string.Format(Strings.PackConditionNotAllowedForKind, string.Join(", ", allowed)));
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
            else if (modifier.DieByLevel is not null || modifier.Weapons is not null || modifier.SimpleMelee is not null)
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
                if (kind is ItemModifierKind.HitDiceRecovery or ItemModifierKind.MartialArts)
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
                    or ItemModifierKind.HitDiceRecovery or ItemModifierKind.MartialArts)
                {
                    AddError(path, Strings.PackModifierNoFormulas);
                    return false;
                }

                if (string.IsNullOrEmpty(trimmed) || trimmed.Length > ShortTextMaxLength
                    || ModifierFormula.Parse(trimmed, allowWalk: kind == ItemModifierKind.Speed) is null)
                {
                    AddError(path, kind == ItemModifierKind.Speed
                        ? Strings.PackFormulaInvalidSpeed
                        : Strings.PackFormulaInvalidTerms);
                    return false;
                }

                formula = trimmed;
                return true;
            default:
                AddError(path, Strings.PackIntegerOrFormula);
                return false;
        }
    }
}
