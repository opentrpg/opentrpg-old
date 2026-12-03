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
        (int SaveDc, int AttackBonus, int? CantripSaveDc, int? CantripAttack) SpellNumbers(string classIndex, string ability)
        {
            BreakdownBuilder DcBase() => new BreakdownBuilder()
                .Add(BreakdownSources.Base, BreakdownLabels.Base, 8)
                .Add(BreakdownSources.Proficiency, BreakdownLabels.Proficiency, _proficiencyBonus)
                .Add(BreakdownSources.Ability, BreakdownLabels.Ability(ability), Mod(ability));
            BreakdownBuilder AttackBase() => new BreakdownBuilder()
                .Add(BreakdownSources.Proficiency, BreakdownLabels.Proficiency, _proficiencyBonus)
                .Add(BreakdownSources.Ability, BreakdownLabels.Ability(ability), Mod(ability));
            var cantrip = _conditions.WithAttack(new ConditionAttackFacts(null, AttackWith.Spell) { Ability = ability, Cantrip = true });
            bool Differs(ItemModifierKind kind) => _featureModifiers
                .Any(m => m.Kind == kind && m.Condition is not null && (m.Target is null || m.Target == classIndex) && FeatureApplies(m) != FeatureApplies(m, cantrip));

            var dcKey = $"{OverrideFields.SpellSaveDc}.{classIndex}";
            var attackKey = $"{OverrideFields.SpellAttackBonus}.{classIndex}";
            var dc = Record(dcKey, WithOverride(Bonuses(DcBase(), ItemModifierKind.SpellSaveDcBonus, classIndex), OverrideFields.SpellSaveDc));
            var attack = Record(attackKey, WithOverride(Bonuses(AttackBase(), ItemModifierKind.SpellAttackBonus, classIndex), OverrideFields.SpellAttackBonus));
            int? cantripDc = null;
            int? cantripAttack = null;
            if (Differs(ItemModifierKind.SpellSaveDcBonus))
            {
                cantripDc = Record(dcKey + CantripSuffix, WithOverride(Bonuses(DcBase(), ItemModifierKind.SpellSaveDcBonus, classIndex, cantrip), OverrideFields.SpellSaveDc));
            }

            if (Differs(ItemModifierKind.SpellAttackBonus))
            {
                cantripAttack = Record(attackKey + CantripSuffix, WithOverride(Bonuses(AttackBase(), ItemModifierKind.SpellAttackBonus, classIndex, cantrip), OverrideFields.SpellAttackBonus));
            }

            return (dc, attack, cantripDc, cantripAttack);
        }

        string CastingAbility(string key, string ability) =>
            _overrides.TryGetValue(OverrideFields.SpellcastingAbility(key), out var chosen) && OverrideFields.AbilityOf(chosen.Value) is { } overridden
                ? overridden
                : ability;
        bool CastingOverridden(string key) => _overrides.ContainsKey(OverrideFields.SpellcastingAbility(key));

        private void CalculateSpellcasting()
        {
            _spellCritical = _featureModifiers
                .Where(m => m.Kind == ItemModifierKind.CriticalRange && (m.Target is null or ModifierTargets.Spell) && FeatureApplies(m) && m.Value is >= 2 and < DefaultCriticalRange)
                .OrderBy(m => m.Value)
                .FirstOrDefault();

            _spellcasting = _classes
                .Where(c => c.Info.SpellcastingAbility is { } ability && Abilities.IsValid(ability) && c.Info.CastsAt(c.Level.Level))
                .Where(c => c.Info.HasSpellsAt(c.Level.Level) || _character.Spells.Any(s => s.ClassIndex == c.Level.ClassIndex))
                .Select(c =>
                {
                    var classIndex = c.Level.ClassIndex;
                    var ability = CastingAbility(classIndex, c.Info.SpellcastingAbility!);
                    var (saveDc, attackBonus, cantripDc, cantripAttack) = SpellNumbers(classIndex, ability);
                    var maxSpellLevel = c.Info.Casting?.MaxSpellLevelAt(c.Level.Level) ?? MaxSpellLevel(c.Info.SlotsByLevel(c.Level.Level));
                    IReadOnlyList<int> noCost = Array.Empty<int>();
                    var preparedMax = PreparedMax(c.Info, c.Level.Level, a => Mod(a == c.Info.SpellcastingAbility ? ability : a));
                    return new SpellcastingValue(classIndex, ability, saveDc, attackBonus, preparedMax)
                    {
                        AbilityOverridden = CastingOverridden(classIndex),
                        MaxSpellLevel = maxSpellLevel,
                        SpellsKnownMax = c.Info.SubclassSpellcasting?.SpellsKnownAt(c.Level.Level),
                        CantripsKnownMax = c.Info.CantripsKnownAt(c.Level.Level),
                        Progression = c.Info.Casting?.Progression ?? c.Info.SubclassSpellcasting?.Progression,
                        HitPointCost = c.Info.Casting?.HitPointCost is { } cost ? cost.Take(maxSpellLevel).ToList() : noCost,
                        UsesResource = c.Info.Casting?.UsesResource,
                        CantripSaveDc = cantripDc,
                        CantripAttackBonus = cantripAttack,
                        CriticalRange = _spellCritical?.Value ?? DefaultCriticalRange,
                        CriticalRangeSource = _spellCritical?.Label,
                    };
                })
                .ToList();

            if (RacialSpellcastingAbility(_input.Race, _input.Subrace) is { } originalRacialAbility)
            {
                const string raceIndex = CharacterSpell.OriginClassIndex;
                var racialAbility = CastingAbility(raceIndex, originalRacialAbility);
                var (saveDc, attackBonus, cantripDc, cantripAttack) = SpellNumbers(raceIndex, racialAbility);
                _spellcasting.Add(new SpellcastingValue(raceIndex, racialAbility, saveDc, attackBonus, null)
                {
                    AbilityOverridden = CastingOverridden(raceIndex),
                    CantripSaveDc = cantripDc,
                    CantripAttackBonus = cantripAttack,
                    CriticalRange = _spellCritical?.Value ?? DefaultCriticalRange,
                    CriticalRangeSource = _spellCritical?.Label,
                });
            }

            foreach (var granted in _choices.GrantedSpellcasting.Where(g => Abilities.IsValid(g.Ability) && _spellcasting.All(s => s.ClassIndex != g.Key)))
            {
                var grantedAbility = CastingAbility(granted.Key, granted.Ability);
                var (saveDc, attackBonus, cantripDc, cantripAttack) = SpellNumbers(granted.Key, grantedAbility);
                _spellcasting.Add(new SpellcastingValue(granted.Key, grantedAbility, saveDc, attackBonus, null)
                {
                    Name = granted.Name,
                    AbilityOverridden = CastingOverridden(granted.Key),
                    CantripSaveDc = cantripDc,
                    CantripAttackBonus = cantripAttack,
                    CriticalRange = _spellCritical?.Value ?? DefaultCriticalRange,
                    CriticalRangeSource = _spellCritical?.Label,
                });
            }
            if (_featureModifiers.Where(m => m.Kind == ItemModifierKind.SpellSaveAutoFail && m.Condition is null && m.Value is >= 1 and <= MaxSaveAutoFail).MaxBy(m => m.Value) is { } autoFail)
            {
                _spellcasting = [.. _spellcasting.Select(s => s with { SaveAutoFail = autoFail.Value, SaveAutoFailSource = autoFail.Label })];
            }

            (_spellSlots, _casterLevel) = CalculateSpellSlots(_classes);
        }

        private void CalculateResources()
        {
            var variables = Variables();
            _choiceResources = _choices.Resources
                .Select(r => (Effect: r, r.Resource, r.Label, ClassLevel: r.ClassIndex is null ? _totalLevel : _classes.FirstOrDefault(c => c.Level.ClassIndex == r.ClassIndex)?.Level.Level ?? 0))
                .Where(r => r.ClassLevel > 0)
                .Select(r => (r.Effect, r.Resource, r.Label, Variables: variables with { OwnerLevel = r.ClassLevel }))
                .Select(r => (r.Effect, r.Resource, r.Label, r.Variables, Breakdown: r.Resource.Calculate(r.Variables, r.Label)))
                .Where(r => r.Breakdown is not null)
                .Select(r => new ResourceTemplate(r.Resource.Key, r.Resource.Name, r.Breakdown!.Total, r.Resource.RechargeAt(r.Variables))
                {
                    RollOnRest = r.Resource.RollOnRest,
                    RechargeRoll = r.Resource.RechargeRoll,
                    RechargeText = r.Resource.RechargeText,
                    Timing = r.Resource.Timing,
                    Allows = r.Resource.Allows,
                    Dice = r.Resource.DiceAt(r.Variables)?.Text,
                    DiceBreakdown = r.Resource.DiceAt(r.Variables, r.Label),
                    Regain = r.Resource.RegainAt(r.Variables),
                    Spend = r.Resource.SpendAt(r.Variables),
                    PlayerRestore = r.Resource.PlayerRestore,
                    Source = r.Label,
                    Breakdown = r.Breakdown,
                    SourceKind = r.Effect.SourceKind,
                    SourceIndex = r.Effect.SourceIndex,
                    SourceDescription = r.Effect.SourceDescription,
                    Localized = r.Resource.Localized,
                    TextSource = r.Resource.TextSource,
                })
                .ToList();
            _choiceResources.AddRange(RacialSpellResources(_input.Race, _input.Subrace, _level, variables));

            (_resistances, _breath) = OriginTraits(_character, _input.Race, _input.Subrace);
            _defenses = Defenses(_input.Race, _input.Subrace, _choices, _resistances);
            _choiceResources.AddRange(NaturalWeaponResources(_defenses.NaturalWeapons, variables));
        }

        private void CalculateClassSaveDcs()
        {
            _classSaveDcs = new List<ClassSaveDcValue>();
            foreach (var c in _classes)
            {
                for (var i = 0; i < c.Info.SaveDcs.Count; i++)
                {
                    var saveDc = c.Info.SaveDcs[i];
                    var key = i == 0 ? $"{ClassSaveDcPrefix}{c.Level.ClassIndex}" : $"{ClassSaveDcPrefix}{c.Level.ClassIndex}.{i + 1}";
                    var dc = Record(
                        key,
                        new BreakdownBuilder()
                            .Add(BreakdownSources.Base, BreakdownLabels.Base, 8)
                            .Add(BreakdownSources.Proficiency, BreakdownLabels.Proficiency, _proficiencyBonus)
                            .Add(BreakdownSources.Ability, BreakdownLabels.Ability(saveDc.Ability), Mod(saveDc.Ability)));
                    _classSaveDcs.Add(new ClassSaveDcValue(c.Level.ClassIndex, saveDc.Name, saveDc.Ability, dc, key) { Source = saveDc.Source, LocalizedJson = saveDc.LocalizedJson });
                }
            }
        }
    }
}
