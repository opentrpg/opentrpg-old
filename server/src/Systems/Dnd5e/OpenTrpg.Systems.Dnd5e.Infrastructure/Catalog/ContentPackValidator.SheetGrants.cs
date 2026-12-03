using System.Globalization;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void SheetGrants(string path, PackGrantsJson grants, Dictionary<string, object?> result)
    {
        if (DamageTypes($"{path}.resistances", grants.Resistances) is { Count: > 0 } resistances)
        {
            result["resistances"] = resistances;
        }

        if (DamageTypes($"{path}.immunities", grants.Immunities) is { Count: > 0 } immunities)
        {
            result["immunities"] = immunities;
        }

        var conditions = new List<string>();
        ForEachText($"{path}.conditionImmunities", grants.ConditionImmunities, (conditionPath, value) =>
        {
            var condition = value.ToLowerInvariant();
            if (Domain.Catalog.DamageTypes.Conditions.Contains(condition, StringComparer.Ordinal) || _packConditions.Contains(condition)
                || _context.Conditions?.Contains(condition) == true)
            {
                if (!conditions.Contains(condition))
                {
                    conditions.Add(condition);
                }
            }
            else
            {
                AddError(conditionPath, string.Format(Strings.PackStateUnknown, string.Join(", ", Domain.Catalog.DamageTypes.Conditions)));
            }
        });
        if (conditions.Count > 0)
        {
            result["conditionImmunities"] = conditions;
        }

        if (grants.Size?.Trim().ToLowerInvariant() is { Length: > 0 } size)
        {
            if (Domain.Catalog.DamageTypes.Sizes.Contains(size, StringComparer.Ordinal))
            {
                result["size"] = size;
            }
            else
            {
                AddError($"{path}.size", string.Format(Strings.PackSizeUnknown, string.Join(", ", Domain.Catalog.DamageTypes.Sizes)));
            }
        }

        if (grants.RemoveSavingThrows is { } remove)
        {
            var from = new List<string>();
            ForEachText($"{path}.removeSavingThrows.from", remove.From, (abilityPath, ability) =>
            {
                var key = ability.ToLowerInvariant();
                if (!Abilities.IsValid(key))
                {
                    AddError(abilityPath, Strings.PackAbilityUnknownHint);
                }
                else if (!from.Contains(key))
                {
                    from.Add(key);
                }
            });

            var choose = RequiredInt($"{path}.removeSavingThrows.choose", remove.Choose, 1, 6);
            if (choose is { } count && from.Count > 0 && count > from.Count)
            {
                AddError($"{path}.removeSavingThrows.choose", Strings.PackCannotExceedSavesFrom);
            }
            else if (choose is { } valid)
            {
                result["removeSavingThrows"] = new { choose = valid, from };
            }
        }

        if (OptionalInt($"{path}.skillChoicesDelta", grants.SkillChoicesDelta, -10, 10) is { } delta and not 0)
        {
            result["skillChoicesDelta"] = delta;
        }

        var lostSkills = new List<string>();
        ForEachText($"{path}.removeSkills", grants.RemoveSkills, (skillPath, skill) =>
        {
            var key = skill.ToLowerInvariant();
            if (!_skills.ContainsKey(key))
            {
                AddError(skillPath, string.Format(Strings.PackSkillUnknownAnimal, skill));
            }
            else if (!lostSkills.Contains(key))
            {
                lostSkills.Add(key);
            }
        });
        if (lostSkills.Count > 0)
        {
            result["removeSkills"] = lostSkills;
        }

        var weapons = new List<object>();
        ForEach($"{path}.naturalWeapons", grants.NaturalWeapons, (weaponPath, weapon) =>
        {
            var name = RequiredText($"{weaponPath}.name", weapon.Name, NaturalWeapon.NameMaxLength);
            var damage = NaturalWeaponDice($"{weaponPath}.damage", weapon.Damage);
            var byLevel = new SortedDictionary<int, string>();
            foreach (var (levelText, dice) in weapon.DamageByCharacterLevel ?? [])
            {
                var levelPath = $"{weaponPath}.damageByCharacterLevel.{levelText}";
                if (!int.TryParse(levelText, NumberStyles.None, CultureInfo.InvariantCulture, out var level) || level is < 1 or > 20)
                {
                    AddError(levelPath, Strings.PackLevelRange1To20);
                }
                else if (NaturalWeaponDice(levelPath, dice) is { } levelDice)
                {
                    byLevel[level] = levelDice;
                }
                else if (string.IsNullOrWhiteSpace(dice))
                {
                    AddError(levelPath, Strings.PackRequiredField);
                }
            }

            if (damage is null && byLevel.Count == 0)
            {
                AddError($"{weaponPath}.damage", Strings.PackDamageOrByCharacterLevel);
            }

            var damageType = weapon.DamageType?.Trim().ToLowerInvariant();
            if (string.IsNullOrEmpty(damageType))
            {
                AddError($"{weaponPath}.damageType", Strings.PackRequiredField);
            }
            else if (!KnownDamageType(damageType))
            {
                AddError($"{weaponPath}.damageType", string.Format(Strings.PackDamageTypeUnknown, string.Join(", ", DamageTypeIndexes)));
            }

            var reach = OptionalInt($"{weaponPath}.reach", weapon.Reach, 5, 30);
            var uses = Uses($"{weaponPath}.uses", weapon.Uses);
            if (name is null)
            {
                return;
            }

            var entry = new Dictionary<string, object?> { ["name"] = name, ["damageType"] = damageType };
            if (damage is not null)
            {
                entry["damage"] = damage;
            }

            if (byLevel.Count > 0)
            {
                entry["damageByCharacterLevel"] = byLevel.ToDictionary(p => p.Key.ToString(CultureInfo.InvariantCulture), p => p.Value);
            }

            if (weapon.Finesse == true)
            {
                entry["finesse"] = true;
            }

            if (reach is { } feet and not 5)
            {
                entry["reach"] = feet;
            }

            if (uses is not null)
            {
                entry["uses"] = uses;
            }

            weapons.Add(entry);
        });
        if (weapons.Count > 0)
        {
            result["naturalWeapons"] = weapons;
        }
    }
}
