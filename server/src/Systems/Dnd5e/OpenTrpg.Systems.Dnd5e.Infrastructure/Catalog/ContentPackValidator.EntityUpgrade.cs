using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private readonly List<(string Path, string SetId, EntityUpgradeRule Upgrade)> _entityUpgrades = [];

    private string? EntityUpgrade(string path, PackEntityUpgradeJson? upgrade, string setId, bool optionResource)
    {
        if (upgrade is null)
        {
            return null;
        }

        var errors = _errors.Count;
        var entity = Reference($"{path}.entity", upgrade.Entity);
        if (entity is null && string.IsNullOrWhiteSpace(upgrade.Entity))
        {
            AddError($"{path}.entity", Strings.PackRequiredField);
        }

        if (upgrade.Resource is not null && optionResource)
        {
            AddError($"{path}.resource", Strings.PackEntityUpgradeResourceTwice);
        }

        var seats = new List<EntitySeatRule>();
        SeatRows($"{path}.seats", upgrade.Seats, seats);
        var rule = new EntityUpgradeRule
        {
            Entity = entity ?? string.Empty,
            StatBlock = StatBlockPatch($"{path}.statBlock", upgrade.StatBlock),
            Modifiers = upgrade.Modifiers is null ? [] : LevelChoiceJson.ParseModifiers(ChoiceModifiers($"{path}.modifiers", upgrade.Modifiers)),
            Seats = seats,
            Slots = EntitySlotRows($"{path}.slots", upgrade.Slots),
            Toggles = Toggles($"{path}.toggles", upgrade.Toggles),
            InstalledEnhancement = Enhancement($"{path}.installedEnhancement", upgrade.InstalledEnhancement),
        };
        if (_errors.Count != errors || entity is null)
        {
            return null;
        }

        _entityUpgrades.Add((path, setId, rule));
        return EntityRuleJson.ToJson(rule);
    }

    private EntityStatBlockPatch? StatBlockPatch(string path, PackEntityStatBlockPatchJson? patch)
    {
        if (patch is null)
        {
            return null;
        }

        return new EntityStatBlockPatch
        {
            Size = Size($"{path}.size", patch.Size),
            Speed = Feet($"{path}.speed", patch.Speed, k => FormulaVocabulary.SpeedModes.Contains(k), [.. FormulaVocabulary.SpeedModes], EntityMaxFeet),
            Abilities = Feet($"{path}.abilities", patch.Abilities, Abilities.IsValid, [.. Abilities.All], EntityMaxScore, 1),
            Senses = Feet($"{path}.senses", patch.Senses, EntitySenses.Contains, EntitySenses, EntityMaxFeet),
            Attacks = EntityAttacks($"{path}.attacks", patch.Attacks),
            DamageResistances = DamageTypes($"{path}.damageResistances", patch.DamageResistances),
        };
    }

    private List<EntityToggleRule> Toggles(string path, List<PackEntityToggleJson?>? rows)
    {
        var result = new List<EntityToggleRule>();
        ForEach(path, rows, (togglePath, toggle) =>
        {
            var key = Reference($"{togglePath}.key", toggle.Key);
            if (key is null)
            {
                AddError($"{togglePath}.key", Strings.PackRequiredField);
            }
            else if (result.Any(t => t.Key == key))
            {
                AddError($"{togglePath}.key", string.Format(Strings.PackEntitySlotDuplicate, key));
            }

            result.Add(new EntityToggleRule
            {
                Key = key ?? string.Empty,
                Name = RequiredText($"{togglePath}.name", toggle.Name, CharacterEntity.NameMaxLength),
                Localized = Nested(togglePath, toggle, toggle.Localized),
                Size = Size($"{togglePath}.size", toggle.Size),
                Speed = Feet($"{togglePath}.speed", toggle.Speed, k => FormulaVocabulary.SpeedModes.Contains(k), [.. FormulaVocabulary.SpeedModes], EntityMaxFeet),
                BlocksEntering = toggle.BlocksEntering ?? false,
            });
        });
        return result;
    }

    private EntityEnhancementRule? Enhancement(string path, PackEntityEnhancementJson? enhancement)
    {
        if (enhancement is null)
        {
            return null;
        }

        var modifiers = new List<ItemModifier>();
        var parsed = enhancement.Modifiers is null ? [] : LevelChoiceJson.ParseModifiers(ChoiceModifiers($"{path}.modifiers", enhancement.Modifiers));
        foreach (var modifier in parsed)
        {
            if (!EntityUpgradeRule.EnhancementKinds.Contains(modifier.Kind) || modifier.Condition is not null || modifier.Formula is not null)
            {
                AddError($"{path}.modifiers", OneOf([.. EntityUpgradeRule.EnhancementKinds.Select(k => k.ToString())]));
                continue;
            }

            modifiers.Add(new ItemModifier(modifier.Kind, null, modifier.Value));
        }

        var properties = new List<string>();
        ForEachText($"{path}.properties", enhancement.Properties, (propertyPath, value) =>
        {
            if (NullableText(propertyPath, value, Dnd5eItemLimits.PropertyMaxLength) is { } property && !properties.Contains(property))
            {
                properties.Add(property);
            }
        });
        return new EntityEnhancementRule
        {
            Modifiers = modifiers,
            Properties = properties,
            Text = NullableText($"{path}.text", enhancement.Text, EntityUpgradeRule.TextMaxLength),
            Localized = Nested(path, enhancement, enhancement.Localized),
        };
    }

    private string? Size(string path, string? value)
    {
        if (value?.Trim() is not { Length: > 0 } text)
        {
            return null;
        }

        var size = CompanionRule.AllSizes.FirstOrDefault(s => string.Equals(s, text, StringComparison.OrdinalIgnoreCase));
        if (size is null)
        {
            AddError(path, string.Format(Strings.PackSizeUnknown, string.Join(", ", CompanionRule.AllSizes)));
        }

        return size;
    }
}
