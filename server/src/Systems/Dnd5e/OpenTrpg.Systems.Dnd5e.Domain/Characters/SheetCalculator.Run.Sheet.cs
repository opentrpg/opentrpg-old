using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class SheetCalculator
{
    private sealed partial class Run
    {
        private void CalculateTraits()
        {
            _deathSaves = _featureModifiers
                .Where(m => m.Kind == ItemModifierKind.DeathSaveFailures && FeatureApplies(m) && m.Value > DefaultDeathSaveFailures)
                .OrderByDescending(m => m.Value)
                .FirstOrDefault();
            _hitDiceRecovery = _featureModifiers.FirstOrDefault(m => m.Kind == ItemModifierKind.HitDiceRecovery && m.Target == ModifierTargets.All && FeatureApplies(m));
            (_size, _sizeSource) = SizeOf(_input.Race, _input.Subrace, _choices);
            _breathWeapon = null;
            if (_breath is { } chosen && chosen.Option.BreathWeapon is { } weapon)
            {
                var dc = Record(
                    BreathWeaponDcKey,
                    new BreakdownBuilder()
                        .Add(BreakdownSources.Base, BreakdownLabels.Base, 8)
                        .Add(BreakdownSources.Ability, BreakdownLabels.Ability(Abilities.Con), Mod(Abilities.Con))
                        .Add(BreakdownSources.Proficiency, BreakdownLabels.Proficiency, _proficiencyBonus));
                _breathWeapon = new BreathWeaponValue(
                    weapon.Name,
                    chosen.Source,
                    chosen.Option.DamageType ?? string.Empty,
                    weapon.DiceAt(Variables()) ?? string.Empty,
                    weapon.SaveAbility,
                    weapon.Area,
                    dc);
            }
        }

        private CharacterSheet CreateSheet()
        {
            return new CharacterSheet
            {
                Abilities = _abilities,
                TotalLevel = _totalLevel,
                ProficiencyBonus = _proficiencyBonus,
                SavingThrows = _savingThrows,
                Skills = _skills,
                PassivePerception = _passivePerception,
                Initiative = _initiative,
                ArmorClass = _armorClass,
                Speed = _speed,
                HitPointsMax = _hitPointsMax,
                HitDice = _classes
                    .Select(c => new HitDiceValue(c.Level.ClassIndex, c.Info.HitDie, c.Level.Level, _character.HitDiceRemaining(c.Level.ClassIndex)))
                    .ToList(),
                Spellcasting = _spellcasting,
                MulticlassCasterLevel = _casterLevel,
                SpellSlotsMax = _spellSlots,
                PactMagic = CalculatePactMagic(_classes),
                OverriddenFields = [.. _overrides.Keys.Order(StringComparer.Ordinal)],
                ItemEffects = _modifiers
                    .Where(m => m.Modifier.Kind != ItemModifierKind.AbilitySet || _appliedSets.Contains(m))
                    .Select(m => new AppliedItemEffect(m.ItemName, m.Modifier.Kind, m.Modifier.Target, m.Modifier.Value))
                    .ToList(),
                Breakdowns = _breakdowns,
                FeatureModifiers = _featureModifiers,
                ChoiceResources = _choiceResources,
                WearsArmor = _gear.WearsArmor,
                Conditions = _conditions,
                Resistances = _resistances,
                BreathWeapon = _breathWeapon,
                Immunities = _defenses.Immunities,
                ConditionImmunities = _defenses.ConditionImmunities,
                LostSkills = _lostSkills,
                LostSavingThrows = _lostSaves,
                ClassSaveDcs = _classSaveDcs,
                PassiveInvestigation = _passiveInvestigation,
                PassiveInsight = _passiveInsight,
                AbilityMaxScores = Abilities.All.ToDictionary(a => a, a => AbilityCap(a, _choices).Max),
                Size = _size,
                SizeSource = _sizeSource,
                Speeds = _speeds,
                NaturalWeapons = _defenses.NaturalWeapons,
                DeathSaveFailuresToDie = _deathSaves?.Value ?? DefaultDeathSaveFailures,
                DeathSaveFailuresSource = _deathSaves?.Label,
                RecoversAllHitDice = _hitDiceRecovery is not null,
                HitDiceRecoverySource = _hitDiceRecovery?.Label,
                AttacksPerAction = _attacksPerAction?.Value ?? 1,
                AttacksPerActionSource = _attacksPerAction?.Label,
                Senses = _senses,
                Triggers = _triggers,
                Counters = _counters,
                CounterActions = _counterActions,
                AtWillSpells = [.. _choices.AtWillSpells, .. RacialAtWillSpells(_input.Race, _input.Subrace)],
            };
        }
    }
}
