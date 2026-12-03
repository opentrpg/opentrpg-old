using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private EntityStatBlockRule EntityStatBlock(string path, PackEntityStatBlockJson? block, bool vehicle)
    {
        if (block is null)
        {
            return new EntityStatBlockRule();
        }

        string? size = null;
        if (block.Size?.Trim() is { Length: > 0 } sizeText)
        {
            size = CompanionRule.AllSizes.FirstOrDefault(s => string.Equals(s, sizeText, StringComparison.OrdinalIgnoreCase));
            if (size is null)
            {
                AddError($"{path}.size", string.Format(Strings.PackSizeUnknown, string.Join(", ", CompanionRule.AllSizes)));
            }
        }

        if (vehicle && block.HitPoints is null)
        {
            AddError($"{path}.hitPoints", Strings.PackRequiredField);
        }

        return new EntityStatBlockRule
        {
            Size = size,
            ArmorClass = block.ArmorClass is null ? null : FormulaText($"{path}.armorClass", block.ArmorClass, EntityBlockVocabulary)?.Text,
            HitPoints = block.HitPoints is null ? null : FormulaText($"{path}.hitPoints", block.HitPoints, EntityBlockVocabulary)?.Text,
            Speed = Feet($"{path}.speed", block.Speed, k => FormulaVocabulary.SpeedModes.Contains(k), [.. FormulaVocabulary.SpeedModes], EntityMaxFeet),
            Abilities = Feet($"{path}.abilities", block.Abilities, Abilities.IsValid, [.. Abilities.All], EntityMaxScore, 1),
            DamageResistances = DamageTypes($"{path}.damageResistances", block.DamageResistances),
            DamageImmunities = DamageTypes($"{path}.damageImmunities", block.DamageImmunities),
            ConditionImmunities = ConditionList($"{path}.conditionImmunities", block.ConditionImmunities),
            Senses = Feet($"{path}.senses", block.Senses, EntitySenses.Contains, EntitySenses, EntityMaxFeet),
            Attacks = EntityAttacks($"{path}.attacks", block.Attacks),
        };
    }

    private Dictionary<string, int> Feet(string path, Dictionary<string, int?>? values, Func<string, bool> isKey, string[] keys, int max, int min = 0)
    {
        var result = new Dictionary<string, int>(StringComparer.Ordinal);
        foreach (var (key, value) in values ?? [])
        {
            if (!isKey(key))
            {
                AddError($"{path}.{key}", OneOf(keys));
            }
            else if (RequiredInt($"{path}.{key}", value, min, max) is { } number)
            {
                result[key] = number;
            }
        }

        return result;
    }

    private List<string> ConditionList(string path, List<string?>? values)
    {
        var result = new List<string>();
        ForEachText(path, values, (conditionPath, value) =>
        {
            var condition = value.ToLowerInvariant();
            if (Domain.Catalog.DamageTypes.Conditions.Contains(condition, StringComparer.Ordinal) || _packConditions.Contains(condition) || _context.Conditions?.Contains(condition) == true)
            {
                result.Add(condition);
            }
            else
            {
                AddError(conditionPath, string.Format(Strings.PackStateUnknown, string.Join(", ", Domain.Catalog.DamageTypes.Conditions)));
            }
        });
        return [.. result.Distinct(StringComparer.Ordinal)];
    }

    private List<EntityAttackRule> EntityAttacks(string path, List<PackEntityAttackJson?>? attacks)
    {
        var result = new List<EntityAttackRule>();
        ForEach(path, attacks, (attackPath, attack) =>
        {
            var damage = new List<EntityDamageRule>();
            ForEach($"{attackPath}.damage", attack.Damage, (damagePath, entry) =>
            {
                var dice = DiceOnly($"{damagePath}.dice", entry.Dice, required: true);
                var type = entry.Type?.Trim().ToLowerInvariant();
                if (type is not null && !KnownDamageType(type))
                {
                    AddError($"{damagePath}.type", string.Format(Strings.PackDamageTypeUnknown, string.Join(", ", DamageTypeIndexes)));
                }

                damage.Add(new EntityDamageRule(dice ?? string.Empty, type));
            });
            if (damage.Count == 0)
            {
                AddError($"{attackPath}.damage", Strings.PackRequiredField);
            }

            result.Add(new EntityAttackRule
            {
                Name = RequiredText($"{attackPath}.name", attack.Name, CharacterEntity.NameMaxLength),
                Localized = Nested(attackPath, attack, attack.Localized),
                Range = NullableText($"{attackPath}.range", attack.Range, ShortTextMaxLength),
                Damage = damage,
            });
        });
        return result;
    }
}
