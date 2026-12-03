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
        private readonly SheetInput _input;
        private readonly Dnd5eCharacter _character;
        private readonly Dictionary<string, CharacterOverride> _overrides;
        private readonly List<ResolvedClass> _classes;
        private readonly EquippedGear _gear;
        private readonly ChoiceEffects _choices;
        private readonly Dictionary<string, ValueBreakdown> _breakdowns = new(StringComparer.Ordinal);
        private readonly List<ActiveModifier> _modifiers;
        private readonly HashSet<ActiveModifier> _appliedSets = new(ReferenceEqualityComparer.Instance);
        private readonly ConditionContext _conditions;
        private IReadOnlyList<FeatureModifier> _featureModifiers;
        private Dictionary<string, AbilityValue> _abilities = [];
        private int _totalLevel;
        private int _level;
        private int _proficiencyBonus;
        private List<SourcedValue> _lostSaves = [];
        private List<SourcedValue> _lostSkills = [];
        private Dictionary<string, SavingThrowValue> _savingThrows = [];
        private List<SkillValue> _skills = [];
        private int _passivePerception;
        private int _passiveInvestigation;
        private int _passiveInsight;
        private int _initiative;
        private int _armorClass;
        private int _speed;
        private List<SpeedValue> _speeds = [];
        private int _hitPointsMax;
        private FeatureModifier? _spellCritical;
        private List<SpellcastingValue> _spellcasting = [];
        private IReadOnlyList<int> _spellSlots = [];
        private int _casterLevel;
        private List<ResourceTemplate> _choiceResources = [];
        private List<ResistanceValue> _resistances = [];
        private (TraitOption Option, string Source)? _breath;
        private DefenseLists _defenses = null!;
        private List<ClassSaveDcValue> _classSaveDcs = [];
        private FeatureModifier? _deathSaves;
        private FeatureModifier? _hitDiceRecovery;
        private string _size = string.Empty;
        private string? _sizeSource;
        private BreathWeaponValue? _breathWeapon;

        public Run(SheetInput input)
        {
            _input = input;
            _character = input.Character;
            _overrides = _character.Overrides.ToDictionary(o => o.Field, StringComparer.Ordinal);
            _classes = ResolveClasses(_character, input.Classes);
            _gear = input.Gear ?? EquippedGear.None;
            _choices = (input.Choices ?? ChoiceEffects.None).WithCounterRows(_character).WithCounterActionUses();
            _modifiers = _gear.Modifiers
                .Where(m => !(m.FromWeapon && m.Modifier.Kind is ItemModifierKind.AttackBonus or ItemModifierKind.DamageBonus))
                .ToList();
            _featureModifiers = _choices.Modifiers;
            _conditions = new ConditionContext { Sheet = ConditionSheetFacts.Of(_character, _gear) with { Occupancy = input.Occupancy } };
        }

        public CharacterSheet Build()
        {
            CalculateAbilities();
            ResolveFeatureModifiers();
            CalculateSavingThrows();
            CalculateSkills();
            CalculatePassives();
            CalculateDefenses();
            CalculateSpeed();
            CalculateHitPoints();
            CalculateSpellcasting();
            CalculateResources();
            CalculateClassSaveDcs();
            CalculateTraits();
            CalculateSenses();
            CalculateTriggers();
            CalculateCounters();
            return CreateSheet();
        }

        BreakdownBuilder Items(BreakdownBuilder builder, ItemModifierKind kind, string? target = null)
        {
            foreach (var m in _modifiers.Where(m => m.Modifier.Kind == kind && (m.Modifier.Target is null || m.Modifier.Target == target)))
            {
                builder.Add(BreakdownSources.Item, m.ItemName, m.Modifier.Value);
            }

            return builder;
        }

        bool FeatureApplies(FeatureModifier m, ConditionContext? context = null) => ConditionEvaluator.Holds(m.Condition, context ?? _conditions);

        BreakdownBuilder Bonuses(BreakdownBuilder builder, ItemModifierKind kind, string? target = null, ConditionContext? context = null)
        {
            foreach (var m in _featureModifiers.Where(m => m.Kind == kind && (m.Target is null || m.Target == target) && FeatureApplies(m, context)))
            {
                builder.AddAll(m.ValueParts);
            }

            return Items(builder, kind, target);
        }

        BreakdownBuilder WithOverride(BreakdownBuilder builder, string field) =>
            _overrides.TryGetValue(field, out var o) ? builder.SetTo(BreakdownSources.Override, BreakdownLabels.Override(o.Note), o.Value) : builder;

        int Record(string key, BreakdownBuilder builder)
        {
            _breakdowns[key] = builder.Build();
            return builder.Total;
        }

        int Mod(string ability) => _abilities[ability].Modifier;

        SheetVariables Variables(string? classIndex = null) => new SheetVariables
        {
            ProficiencyBonus = _proficiencyBonus,
            CharacterLevel = _level,
            ClassLevels = _classes.GroupBy(c => c.Level.ClassIndex, StringComparer.Ordinal).ToDictionary(g => g.Key, g => g.First().Level.Level, StringComparer.Ordinal),
            Modifier = Mod,
            Score = a => _abilities.TryGetValue(a, out var value) ? value.Score : 10,
            Resource = SheetVariables.RemainingOf(_character),
            Counter = _character.CounterValue,
        }.ForClass(classIndex);
        BreakdownBuilder FromAbility(string ability) =>
            new BreakdownBuilder().Add(BreakdownSources.Ability, BreakdownLabels.Ability(ability), Mod(ability));

        FeatureModifier Resolve(FeatureModifier m, int walkingSpeed)
        {
            if (m.ValueTable is { } table)
            {
                var entry = table.At(Variables(m.ClassIndex), ScaleVariables.ClassLevel);
                var tableValue = entry?.Value ?? 0;
                var label = entry is { } found ? $"{m.Label}: {table.Label(found.Variable, ScaleVariables.ClassLevel)}" : m.Label;
                return m with { ValueTable = null, Value = tableValue, Parts = [new BreakdownPart(BreakdownSources.Feature, label, tableValue)] };
            }

            if (m.Formula is not { } formula)
            {
                return m;
            }

            var parts = ModifierFormulas.Parts(formula, m.Kind, m.Label, Variables(m.ClassIndex) with { WalkingSpeed = walkingSpeed });
            return parts is null ? m with { Formula = null, Value = 0 } : m with { Value = parts.Sum(p => p.Value), Parts = parts };
        }
    }
}
