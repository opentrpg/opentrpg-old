using System.Globalization;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    public const int GraftSlotMaxLength = 40;

    private string? ItemEnhancement(string path, PackItemEnhancementJson enhancement)
    {
        var valid = true;
        var sets = new List<string>();
        ForEachText($"{path}.optionSets", enhancement.OptionSets, (setPath, value) =>
        {
            if (Reference(setPath, value) is { } setId && !sets.Contains(setId))
            {
                sets.Add(setId);
                _setReferences.Add((setPath, setId));
            }
        });
        if (sets.Count == 0)
        {
            AddError($"{path}.optionSets", Strings.PackNeedsOptionSet);
            valid = false;
        }
        else if (sets.Count > ItemEnhancementRule.MaxOptionSets)
        {
            AddError($"{path}.optionSets", string.Format(Strings.PackMaxSets, ItemEnhancementRule.MaxOptionSets));
            valid = false;
        }

        var scale = Scale($"{path}.scale", enhancement.Scale);
        var (minKey, maxKey) = ScaleVariables.KeyRange(scale);
        var byLevel = new Dictionary<int, int>();
        if (enhancement.MaxPerItemByLevel is not { Count: > 0 })
        {
            AddError($"{path}.maxPerItemByLevel", Strings.PackRequiredOptionsPerItem);
            valid = false;
        }

        foreach (var (levelText, value) in enhancement.MaxPerItemByLevel ?? [])
        {
            var entryPath = $"{path}.maxPerItemByLevel.{levelText}";
            if (!int.TryParse(levelText, NumberStyles.None, CultureInfo.InvariantCulture, out var level) || level < minKey || level > maxKey)
            {
                AddError(entryPath, scale is null ? Strings.PackKeyMustBeLevel1To20 : string.Format(Strings.PackKeyOutOfRange, minKey, maxKey));
                valid = false;
            }
            else if (RequiredInt(entryPath, value, 1, ItemEnhancementRule.MaxPerItemLimit) is { } count)
            {
                byLevel[level] = count;
            }
            else
            {
                valid = false;
            }
        }

        return valid && (enhancement.Scale is null || scale is not null) ? new ItemEnhancementRule(sets, byLevel) { Scale = scale }.ToJson() : null;
    }

    private string? ItemEffectsOf(string path, PackItemEffectsJson? effects)
    {
        if (effects is null)
        {
            return null;
        }

        var appliesTo = new List<string>();
        ForEachText($"{path}.appliesTo", effects.AppliesTo, (kindPath, value) =>
        {
            var kind = value.Trim().ToLowerInvariant();
            if (!ItemEffects.Kinds.Contains(kind, StringComparer.Ordinal))
            {
                AddError(kindPath, string.Format(Strings.PackAllowedValues, string.Join(", ", ItemEffects.Kinds)));
            }
            else if (!appliesTo.Contains(kind))
            {
                appliesTo.Add(kind);
            }
        });

        string? damageType = null;
        if (NullableText($"{path}.damageType", effects.DamageType, Dnd5eItemLimits.DamageTypeMaxLength)?.ToLowerInvariant() is { } type)
        {
            if (KnownDamageType(type))
            {
                damageType = type;
            }
            else
            {
                AddError($"{path}.damageType", Strings.PackDamageTypeUnknownScoped);
            }
        }

        var result = new ItemEffects
        {
            AppliesTo = appliesTo,
            AttackBonus = OptionalInt($"{path}.attackBonus", effects.AttackBonus, -ItemEffects.MaxBonus, ItemEffects.MaxBonus) ?? 0,
            DamageBonus = OptionalInt($"{path}.damageBonus", effects.DamageBonus, -ItemEffects.MaxBonus, ItemEffects.MaxBonus) ?? 0,
            ArmorClassBonus = OptionalInt($"{path}.armorClassBonus", effects.ArmorClassBonus, -ItemEffects.MaxBonus, ItemEffects.MaxBonus) ?? 0,
            AddProperties = TextList($"{path}.addProperties", effects.AddProperties, ItemLimits.MaxListEntries, Dnd5eItemLimits.PropertyMaxLength)
                .Select(p => p.ToLowerInvariant())
                .Distinct(StringComparer.Ordinal)
                .ToList(),
            DamageStep = OptionalInt($"{path}.damageStep", effects.DamageStep, -ItemEffects.MaxDamageSteps, ItemEffects.MaxDamageSteps) ?? 0,
            DamageType = damageType,
            Uses = GrantUsesOf(Uses($"{path}.uses", effects.Uses)),
        };
        return result.ToJson();
    }

    private string? GraftSlot(string path, PackGraftJson graft) =>
        RequiredText($"{path}.slot", graft.Slot, GraftSlotMaxLength).ToLowerInvariant() is { Length: > 0 } slot ? slot : null;
}
