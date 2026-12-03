using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void Item(string path, PackItemJson item, ContentPackRows rows)
    {
        var index = Index($"{path}.index", "items", item.Index);
        var name = RequiredText($"{path}.name", item.Name, NameMaxLength);

        ItemCategory category = default;
        if (string.IsNullOrWhiteSpace(item.Category) && ImpliedCategory(item) is { } implied)
        {
            category = implied;
        }
        else if (string.IsNullOrWhiteSpace(item.Category))
        {
            AddError($"{path}.category", Strings.PackRequiredField);
        }
        else if (!EnumNames.TryParse(item.Category.Trim(), out category))
        {
            AddError($"{path}.category", string.Format(Strings.PackCategoryUnknown, string.Join(", ", Enum.GetNames<ItemCategory>())));
        }

        ItemRarity? rarity = null;
        if (!string.IsNullOrWhiteSpace(item.Rarity))
        {
            if (EnumNames.TryParse<ItemRarity>(item.Rarity.Trim(), out var parsed))
            {
                rarity = parsed;
            }
            else
            {
                AddError($"{path}.rarity", string.Format(Strings.PackRarityUnknown, string.Join(", ", Enum.GetNames<ItemRarity>())));
            }
        }

        var modifiers = new List<ItemModifier>();
        if (item.Modifiers is { Count: > Dnd5eItemLimits.MaxModifiers })
        {
            AddError($"{path}.modifiers", string.Format(Strings.PackItemMaxModifiers, Dnd5eItemLimits.MaxModifiers));
        }
        else
        {
            ForEach($"{path}.modifiers", item.Modifiers, (modifierPath, modifier) =>
            {
                if (string.IsNullOrWhiteSpace(modifier.Kind))
                {
                    AddError($"{modifierPath}.kind", Strings.PackRequiredField);
                    return;
                }

                if (!EnumNames.TryParse<ItemModifierKind>(modifier.Kind.Trim(), out var kind) || !ItemModifier.IsItemKind(kind))
                {
                    AddError($"{modifierPath}.kind", string.Format(Strings.PackModifierKindUnknown, string.Join(", ", Enum.GetValues<ItemModifierKind>().Where(ItemModifier.IsItemKind))));
                    return;
                }

                if (modifier.Value is not { } value)
                {
                    AddError($"{modifierPath}.value", Strings.PackRequiredField);
                    return;
                }

                var candidate = new ItemModifier(kind, modifier.Target, value);
                if (candidate.Validate() is { } error)
                {
                    AddError(modifierPath, error);
                    return;
                }

                modifiers.Add(candidate.Normalize());
            });
        }

        var data = new Dnd5eItemData
        {
            Name = name,
            LocalizedNamesJson = LocalizedNames($"{path}.localizedNames", item.LocalizedNames),
            Category = category,
            Subcategory = OptionalText($"{path}.subcategory", item.Subcategory, ItemLimits.SubcategoryMaxLength),
            Rarity = rarity,
            RequiresAttunement = item.RequiresAttunement ?? false,
            Cost = OptionalInt($"{path}.costCp", item.CostCp, 0, ItemLimits.MaxCost),
            WeightLb = OptionalDecimal($"{path}.weightLb", item.WeightLb, 0, ItemLimits.MaxWeight),
            DamageDice = NullableText($"{path}.damageDice", item.DamageDice, Dnd5eItemLimits.DiceMaxLength),
            DamageType = NullableText($"{path}.damageType", item.DamageType, Dnd5eItemLimits.DamageTypeMaxLength),
            VersatileDice = NullableText($"{path}.versatileDice", item.VersatileDice, Dnd5eItemLimits.DiceMaxLength),
            Properties = TextList($"{path}.properties", item.Properties, ItemLimits.MaxListEntries, Dnd5eItemLimits.PropertyMaxLength),
            RangeNormal = OptionalInt($"{path}.rangeNormal", item.RangeNormal, 0, Dnd5eItemLimits.MaxRange),
            RangeLong = OptionalInt($"{path}.rangeLong", item.RangeLong, 0, Dnd5eItemLimits.MaxRange),
            ArmorClassBase = OptionalInt($"{path}.armorClassBase", item.ArmorClassBase, 0, Dnd5eItemLimits.MaxArmorClass),
            AddDexModifier = item.AddDexModifier,
            MaxDexBonus = OptionalInt($"{path}.maxDexBonus", item.MaxDexBonus, 0, Dnd5eItemLimits.MaxDexBonus),
            StrengthMinimum = OptionalInt($"{path}.strengthMinimum", item.StrengthMinimum, 0, Dnd5eItemLimits.MaxStrengthMinimum),
            StealthDisadvantage = item.StealthDisadvantage ?? false,
            Description = Paragraphs($"{path}.description", item.Description),
            Effects = TextList($"{path}.effects", item.Effects, ItemLimits.MaxListEntries, Dnd5eItemLimits.EffectMaxLength),
            Modifiers = modifiers,
        };
        data = WithItemSections(path, item, data);

        if (index is not null)
        {
            rows.Items.Add((index, data.ToTemplateData() with { ProvenanceJson = Provenance(path, item.Provenance) }));
        }
    }
}
