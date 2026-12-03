using System.Globalization;
using System.Text;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class CombatCalculator
{
    private sealed partial class AttackRun
    {
        private AttackValue WeaponAttack(EquippedWeapon weapon)
        {
            var item = weapon.Item;
            var rules = item.Dnd5e;
            var ranged = IsRanged(item);
            var firearm = HasProperty(item, FirearmProperty);
            var monkWeapon = _martialArts is not null && IsMonkWeapon(weapon, _martialArts);
            var useDex = IsRanged(item) || ((HasProperty(item, Finesse) || monkWeapon) && _dex > _str);
            var ability = useDex ? Abilities.Dex : Abilities.Str;
            var facts = WeaponFacts(item, ranged, ability, _equippedWeapons.Count > 1) with { Mode = weapon.Modes?.Active.Key };
            var context = _conditions.WithAttack(facts);
            var versatile = _conditions.WithAttack(facts with { Grip = WeaponGrip.TwoHanded });
            var proficient = IsProficient(_weaponKeys, weapon);
            var active = rules.IsActive(equipped: true, weapon.Attuned);
            var ownAttack = active ? rules.Modifiers.Where(m => m.Kind == ItemModifierKind.AttackBonus).Sum(m => m.Value) : 0;
            var ownDamage = active ? rules.Modifiers.Where(m => m.Kind == ItemModifierKind.DamageBonus).Sum(m => m.Value) : 0;

            var attack = new BreakdownBuilder().Add(BreakdownSources.Ability, BreakdownLabels.Ability(ability), _sheet.Modifier(ability));
            if (proficient)
            {
                attack.Add(BreakdownSources.Proficiency, BreakdownLabels.Proficiency, _sheet.ProficiencyBonus);
            }

            var addAbility = weapon.Rules.AddAbilityToDamage ?? !firearm;
            var damageBonus = addAbility
                ? new BreakdownBuilder().Add(BreakdownSources.Ability, BreakdownLabels.Ability(ability), _sheet.Modifier(ability))
                : new BreakdownBuilder();
            if (ownAttack != 0)
            {
                attack.Add(BreakdownSources.Item, item.Name, ownAttack);
            }

            if (ownDamage != 0)
            {
                damageBonus.Add(BreakdownSources.Item, item.Name, ownDamage);
            }

            if (active)
            {
                foreach (var bonus in weapon.EnhancementBonuses.Where(b => b.Modifier.Target is null))
                {
                    if (bonus.Modifier.Kind == ItemModifierKind.AttackBonus)
                    {
                        attack.Add(BreakdownSources.Item, bonus.Label, bonus.Modifier.Value);
                    }
                    else if (bonus.Modifier.Kind == ItemModifierKind.DamageBonus)
                    {
                        damageBonus.Add(BreakdownSources.Item, bonus.Label, bonus.Modifier.Value);
                    }
                }
            }

            attack.AddAll(_globalAttack).AddAll(FeatureParts(_featureAttack, context));
            var versatileBonus = new BreakdownBuilder().AddAll(damageBonus.Build().Parts).AddAll(_globalDamage)
                .AddAll(FeatureParts(_featureDamage, versatile));
            damageBonus.AddAll(_globalDamage).AddAll(FeatureParts(_featureDamage, context));
            var dice = monkWeapon ? AtLeastDie(rules.DamageDice, _martialArtsDie!.Value) : rules.DamageDice;
            var warnings = weapon.Rules.UnmetRequirements(a => _sheet.Abilities[a].Score, BreakdownLabels.Ability).ToList();
            if (HasProperty(item, Heavy) && SmallSizes.Contains(_sheet.Size))
            {
                warnings.Add(Strings.SheetHeavyWeaponSmallSize);
            }

            var (criticalRange, criticalSource) = Critical(context);
            return new AttackValue(
                weapon.ItemId,
                item.Name,
                attack.Total,
                string.IsNullOrWhiteSpace(dice) ? "0" : FormatDamage(dice, damageBonus.Total),
                rules.DamageType,
                string.IsNullOrWhiteSpace(rules.VersatileDice) ? null : FormatDamage(rules.VersatileDice, versatileBonus.Total),
                FormatRange(rules.RangeNormal, rules.RangeLong),
                rules.Properties,
                rules.Effects.Count == 0 ? null : string.Join("; ", rules.Effects),
                attack.Build(),
                damageBonus.Build())
            {
                CriticalRange = criticalRange,
                CriticalRangeSource = criticalSource,
                Warnings = warnings,
                PowerAttack = PowerAttack(ranged, HasProperty(item, Heavy), proficient, context),
                Ability = ability,
                Melee = !ranged,
                Conditions = context,
                DamageDice = string.IsNullOrWhiteSpace(dice) ? string.Empty : dice,
                VersatileDice = string.IsNullOrWhiteSpace(rules.VersatileDice) ? null : rules.VersatileDice,
                Modes = weapon.Modes,
            };
        }

        private AttackValue NaturalAttack(NaturalWeaponValue natural)
        {
            var weapon = natural.Weapon;
            var ability = weapon.Finesse && _dex > _str ? Abilities.Dex : Abilities.Str;
            var context = _conditions.WithAttack(NaturalFacts(weapon, ability, _equippedWeapons.Count > 0));
            var attack = new BreakdownBuilder()
                .Add(BreakdownSources.Ability, BreakdownLabels.Ability(ability), _sheet.Modifier(ability))
                .Add(BreakdownSources.Proficiency, BreakdownLabels.Proficiency, _sheet.ProficiencyBonus)
                .AddAll(_globalAttack)
                .AddAll(FeatureParts(_featureAttack, context));
            var damage = new BreakdownBuilder()
                .Add(BreakdownSources.Ability, BreakdownLabels.Ability(ability), _sheet.Modifier(ability))
                .AddAll(_globalDamage)
                .AddAll(FeatureParts(_featureDamage, context));
            var dice = weapon.DamageAt(SheetVariables.Of(_sheet, _character)) ?? "1";
            var properties = new List<string>();
            if (weapon.Finesse)
            {
                properties.Add(Finesse);
            }

            if (weapon.Reach > 5)
            {
                properties.Add(Reach);
            }

            var (criticalRange, criticalSource) = Critical(context);
            return new AttackValue(
                null,
                weapon.Name,
                attack.Total,
                FormatDamage(dice, damage.Total),
                weapon.DamageType.Length == 0 ? null : weapon.DamageType,
                null,
                weapon.Reach > 5 ? weapon.Reach.ToString(CultureInfo.InvariantCulture) : null,
                properties,
                natural.Label,
                attack.Build(),
                damage.Build())
            {
                CriticalRange = criticalRange,
                CriticalRangeSource = criticalSource,
                Natural = true,
                Localized = weapon.Localized,
                Ability = ability,
                Conditions = context,
                DamageDice = dice,
            };
        }

        private AttackValue UnarmedAttack()
        {
            var unarmedAbility = _martialArtsDie is not null && _dex > _str ? Abilities.Dex : Abilities.Str;
            var context = _conditions.WithAttack(new ConditionAttackFacts(AttackRange.Melee, AttackWith.Unarmed) { OtherWeapon = _equippedWeapons.Count > 0, Ability = unarmedAbility });
            var unarmedAttack = new BreakdownBuilder()
                .Add(BreakdownSources.Ability, BreakdownLabels.Ability(unarmedAbility), _sheet.Modifier(unarmedAbility))
                .Add(BreakdownSources.Proficiency, BreakdownLabels.Proficiency, _sheet.ProficiencyBonus)
                .AddAll(_globalAttack)
                .AddAll(FeatureParts(_featureAttack, context));
            var unarmedDamage = new BreakdownBuilder()
                .Add(BreakdownSources.Ability, BreakdownLabels.Ability(unarmedAbility), _sheet.Modifier(unarmedAbility))
                .AddAll(_globalDamage)
                .AddAll(FeatureParts(_featureDamage, context));
            var (unarmedCritical, unarmedCriticalSource) = Critical(context);
            return new AttackValue(
                null,
                UnarmedStrikeName,
                unarmedAttack.Total,
                FormatDamage(_martialArtsDie is { } die ? $"1d{die}" : "1", unarmedDamage.Total),
                UnarmedDamageType,
                null,
                null,
                [],
                null,
                unarmedAttack.Build(),
                unarmedDamage.Build())
            {
                CriticalRange = unarmedCritical,
                CriticalRangeSource = unarmedCriticalSource,
                Ability = unarmedAbility,
                Conditions = context,
                DamageDice = _martialArtsDie is { } unarmedDie ? $"1d{unarmedDie}" : "1",
            };
        }
    }
}
