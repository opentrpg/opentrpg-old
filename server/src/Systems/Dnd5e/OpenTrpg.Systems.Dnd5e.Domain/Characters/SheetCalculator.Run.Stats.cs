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
        private void CalculateAbilities()
        {
            _abilities = Abilities.All.ToDictionary(
                a => a,
                a =>
                {
                    var field = OverrideFields.Ability(a);
                    var builder = AbilityScore(_character, a, _input.Race, _input.Subrace, _choices, _modifiers, _appliedSets);
                    var score = Record(field, WithOverride(builder, field).Clamp(AbilityRules.MinScore, AbilityRules.MaxScore, BreakdownLabels.ScoreLimit));
                    return new AbilityValue(score, AbilityRules.Modifier(score), _overrides.ContainsKey(field));
                });

            _totalLevel = _classes.Sum(c => c.Level.Level);
            _level = Math.Max(AbilityRules.MinLevel, _totalLevel);
            _proficiencyBonus = Record(
                OverrideFields.ProficiencyBonus,
                WithOverride(
                    new BreakdownBuilder().Add(BreakdownSources.Base, BreakdownLabels.Level(_level), AbilityRules.ProficiencyBonus(_level)),
                    OverrideFields.ProficiencyBonus));
        }

        private void ResolveFeatureModifiers()
        {
            _featureModifiers = [.. _choices.Modifiers.Where(m => m.Kind != ItemModifierKind.Speed).Select(m => Resolve(m, 0))];
            _lostSaves = LostSavingThrows(_input.Race, _input.Subrace, _choices);
            _lostSkills = LostSkills(_input.Race, _input.Subrace, _choices);
        }

        private void CalculateSavingThrows()
        {
            _savingThrows = Abilities.All.ToDictionary(
                a => a,
                a =>
                {
                    var proficient = HasProficiency(_character, ProficiencyType.SavingThrow, a, SavingThrowProficiencyPrefix) && _lostSaves.All(l => l.Value != a);
                    var field = OverrideFields.Save(a);
                    var builder = FromAbility(a);
                    if (proficient)
                    {
                        builder.Add(BreakdownSources.Proficiency, BreakdownLabels.Proficiency, _proficiencyBonus);
                    }

                    var value = Record(field, WithOverride(Bonuses(builder, ItemModifierKind.SaveBonus, a), field));
                    return new SavingThrowValue(value, proficient, _overrides.ContainsKey(field));
                });
        }

        private void CalculateSkills()
        {
            _skills = _input.Skills.Select(s => Skill(s.Index, s.Name, s.Ability)).ToList();
            var perception = _skills.FirstOrDefault(s => s.Index == PerceptionSkill)
                ?? Skill(PerceptionSkill, PerceptionSkill, Abilities.Wis);
            _passivePerception = Record(
                OverrideFields.PassivePerception,
                WithOverride(
                    Bonuses(
                        new BreakdownBuilder()
                            .Add(BreakdownSources.Base, BreakdownLabels.Base, 10)
                            .AddAll(_breakdowns[OverrideFields.Skill(PerceptionSkill)].Parts),
                        ItemModifierKind.PassiveBonus,
                        ModifierTargets.Perception),
                    OverrideFields.PassivePerception));
        }

        SkillValue Skill(string index, string name, string ability)
        {
            var proficiency = _lostSkills.Any(l => l.Value == index) ? null : FindProficiency(_character, ProficiencyType.Skill, index, SkillProficiencyPrefix);
            var expertise = proficiency?.Expertise ?? false;
            var field = OverrideFields.Skill(index);
            var builder = FromAbility(ability);
            if (proficiency is not null)
            {
                builder.Add(BreakdownSources.Proficiency, BreakdownLabels.Proficiency, _proficiencyBonus);
            }

            if (expertise)
            {
                builder.Add(BreakdownSources.Expertise, BreakdownLabels.Expertise, _proficiencyBonus);
            }

            var value = Record(field, WithOverride(Bonuses(builder, ItemModifierKind.SkillBonus, index), field));
            return new SkillValue(index, name, ability, value, proficiency is not null, expertise, _overrides.ContainsKey(field));
        }

        private void CalculatePassives()
        {
            _passiveInvestigation = Passive(PassiveInvestigationKey, InvestigationSkill, Abilities.Int);
            _passiveInsight = Passive(PassiveInsightKey, InsightSkill, Abilities.Wis);
        }

        int Passive(string key, string skillIndex, string ability)
        {
            var skillParts = _breakdowns.TryGetValue(OverrideFields.Skill(skillIndex), out var skillBreakdown)
                ? skillBreakdown.Parts
                : FromAbility(ability).Build().Parts;
            return Record(
                key,
                Bonuses(new BreakdownBuilder().Add(BreakdownSources.Base, BreakdownLabels.Base, 10).AddAll(skillParts), ItemModifierKind.PassiveBonus, skillIndex));
        }

        private void CalculateDefenses()
        {
            _initiative = Record(
                OverrideFields.Initiative,
                WithOverride(Bonuses(FromAbility(Abilities.Dex), ItemModifierKind.InitiativeBonus), OverrideFields.Initiative));

            _armorClass = Record(
                OverrideFields.ArmorClass,
                WithOverride(
                    Bonuses(ArmorClass(_gear, Mod, _featureModifiers.Where(m => m.Kind == ItemModifierKind.ArmorClassFormula && FeatureApplies(m))), ItemModifierKind.ArmorClassBonus),
                    OverrideFields.ArmorClass));
        }

        private void CalculateSpeed()
        {
            var speedBuilder = _input.Race is { } race
                ? new BreakdownBuilder().Add(BreakdownSources.Race, BreakdownLabels.Race, race.Speed)
                : new BreakdownBuilder().Add(BreakdownSources.Base, BreakdownLabels.BaseSpeed, DefaultSpeed);
            if (_input.Race is not null && _input.Subrace?.Speed is { } subraceSpeed && subraceSpeed != _input.Race.Speed)
            {
                speedBuilder.Add(BreakdownSources.Subrace, _input.Subrace.Name.Length > 0 ? _input.Subrace.Name : BreakdownLabels.Subrace, subraceSpeed - _input.Race.Speed);
            }

            if (_gear.ArmorStrengthMinimum is { } strengthMinimum && _abilities[Abilities.Str].Score < strengthMinimum && !IgnoresArmorStrength())
            {
                speedBuilder.Add(BreakdownSources.Armor, BreakdownLabels.ArmorStrength(_gear.ArmorName ?? BreakdownLabels.Armor, strengthMinimum), ArmorStrengthPenalty);
            }

            _speed = Record(
                OverrideFields.Speed,
                WithOverride(Bonuses(speedBuilder, ItemModifierKind.SpeedBonus).Clamp(0, int.MaxValue, BreakdownLabels.Minimum), OverrideFields.Speed));

            var speedModifiers = _choices.Modifiers.Where(m => m.Kind == ItemModifierKind.Speed && m.Target is not null && FeatureApplies(m)).Select(m => Resolve(m, _speed)).ToList();
            _featureModifiers = [.. _featureModifiers, .. speedModifiers];
            _speeds = new List<SpeedValue>();
            foreach (var mode in ModifierTargets.Speeds)
            {
                if (speedModifiers.Where(m => m.Target == mode).OrderByDescending(m => m.Value).FirstOrDefault() is { } best)
                {
                    _speeds.Add(new SpeedValue(mode, Record(SpeedKey(mode), new BreakdownBuilder().AddAll(best.ValueParts).Clamp(0, int.MaxValue, BreakdownLabels.Minimum)))
                    {
                        Tags = best.Tags,
                    });
                }
            }
        }

        private bool IgnoresArmorStrength() =>
            (_input.Race?.Grants.IgnoreArmorStrength ?? false) || (_input.Subrace?.Grants.IgnoreArmorStrength ?? false) || _choices.Grants.Any(g => g.Grants.IgnoreArmorStrength);

        private void CalculateHitPoints()
        {
            var hitPointsBuilder = _character.HpMode == HpMode.Fixed
                ? AverageHitPoints(_classes, Mod(Abilities.Con), _character.HitPointRolls())
                : new BreakdownBuilder();
            _hitPointsMax = Record(
                OverrideFields.HitPointsMax,
                Bonuses(WithOverride(hitPointsBuilder, OverrideFields.HitPointsMax), ItemModifierKind.HitPointsMaxBonus)
                    .Clamp(0, int.MaxValue, BreakdownLabels.Minimum));
        }
    }
}
