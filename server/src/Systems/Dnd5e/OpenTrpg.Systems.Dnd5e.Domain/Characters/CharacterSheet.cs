using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record AbilityValue(int Score, int Modifier, bool Overridden);

public sealed record SavingThrowValue(int Value, bool Proficient, bool Overridden);

public sealed record SkillValue(string Index, string Name, string Ability, int Value, bool Proficient, bool Expertise, bool Overridden);

public sealed record HitDiceValue(string ClassIndex, int Die, int Total, int Remaining);

public sealed record SpellcastingValue(string ClassIndex, string Ability, int SaveDc, int AttackBonus, int? PreparedMax)
{
    public string? Name { get; init; }

    public bool AbilityOverridden { get; init; }

    public int MaxSpellLevel { get; init; }

    public int? SpellsKnownMax { get; init; }

    public int? CantripsKnownMax { get; init; }

    public string? Progression { get; init; }

    public IReadOnlyList<int> HitPointCost { get; init; } = Array.Empty<int>();

    public string? UsesResource { get; init; }

    public bool PreparesSpells => PreparedMax is not null && MaxSpellLevel > 0;

    public int? CantripSaveDc { get; init; }

    public int? CantripAttackBonus { get; init; }

    public int CriticalRange { get; init; } = SheetCalculator.DefaultCriticalRange;

    public string? CriticalRangeSource { get; init; }

    public int? SaveAutoFail { get; init; }

    public string? SaveAutoFailSource { get; init; }
}

public sealed record ClassSaveDcValue(string ClassIndex, string Name, string Ability, int Dc, string BreakdownKey)
{
    public string? Source { get; init; }

    public string? LocalizedJson { get; init; }
}

public sealed record SourcedValue(string Value, string Source, string Label);

public sealed record NaturalWeaponValue(NaturalWeapon Weapon, string Label);

public sealed record SpeedValue(string Mode, int Feet)
{
    public IReadOnlyList<string> Tags { get; init; } = [];
}

public sealed record ResistanceValue(string DamageType, string Source, string Label);

public sealed record BreathWeaponValue(string Name, string Source, string DamageType, string Dice, string SaveAbility, string Area, int Dc);

public sealed record PactMagicValue(int SlotLevel, int Slots);

public sealed record AppliedItemEffect(string ItemName, ItemModifierKind Kind, string? Target, int Value);

public sealed record CharacterSheet
{
    public required IReadOnlyDictionary<string, AbilityValue> Abilities { get; init; }

    public required int TotalLevel { get; init; }

    public required int ProficiencyBonus { get; init; }

    public required IReadOnlyDictionary<string, SavingThrowValue> SavingThrows { get; init; }

    public required IReadOnlyList<SkillValue> Skills { get; init; }

    public required int PassivePerception { get; init; }

    public required int Initiative { get; init; }

    public required int ArmorClass { get; init; }

    public required int Speed { get; init; }

    public required int HitPointsMax { get; init; }

    public required IReadOnlyList<HitDiceValue> HitDice { get; init; }

    public required IReadOnlyList<SpellcastingValue> Spellcasting { get; init; }

    public required int MulticlassCasterLevel { get; init; }

    public required IReadOnlyList<int> SpellSlotsMax { get; init; }

    public required PactMagicValue? PactMagic { get; init; }

    public required IReadOnlyList<string> OverriddenFields { get; init; }

    public IReadOnlyList<AppliedItemEffect> ItemEffects { get; init; } = [];

    public IReadOnlyDictionary<string, ValueBreakdown> Breakdowns { get; init; } = new Dictionary<string, ValueBreakdown>();

    public IReadOnlyList<FeatureModifier> FeatureModifiers { get; init; } = [];

    public IReadOnlyList<ResourceTemplate> ChoiceResources { get; init; } = [];

    public IReadOnlyList<ResistanceValue> Resistances { get; init; } = [];

    public BreathWeaponValue? BreathWeapon { get; init; }

    public bool WearsArmor { get; init; }

    public ConditionContext Conditions { get; init; } = ConditionContext.Empty;

    public IReadOnlyList<SourcedValue> Immunities { get; init; } = [];

    public IReadOnlyList<SourcedValue> ConditionImmunities { get; init; } = [];

    public IReadOnlyList<SourcedValue> LostSavingThrows { get; init; } = [];

    public IReadOnlyList<SourcedValue> LostSkills { get; init; } = [];

    public IReadOnlyList<ClassSaveDcValue> ClassSaveDcs { get; init; } = [];

    public int PassiveInvestigation { get; init; }

    public int PassiveInsight { get; init; }

    public IReadOnlyDictionary<string, int> AbilityMaxScores { get; init; } = new Dictionary<string, int>();

    public string Size { get; init; } = string.Empty;

    public string? SizeSource { get; init; }

    public IReadOnlyList<SpeedValue> Speeds { get; init; } = [];

    public IReadOnlyList<NaturalWeaponValue> NaturalWeapons { get; init; } = [];

    public int DeathSaveFailuresToDie { get; init; } = SheetCalculator.DefaultDeathSaveFailures;

    public string? DeathSaveFailuresSource { get; init; }

    public bool RecoversAllHitDice { get; init; }

    public int AttacksPerAction { get; init; } = 1;

    public string? AttacksPerActionSource { get; init; }

    public IReadOnlyList<SenseValue> Senses { get; init; } = [];

    public IReadOnlyList<SheetTrigger> Triggers { get; init; } = [];

    public IReadOnlyList<SheetCounter> Counters { get; init; } = [];

    public IReadOnlyList<SheetCounterAction> CounterActions { get; init; } = [];

    public string? HitDiceRecoverySource { get; init; }

    public IReadOnlyList<string> AtWillSpells { get; init; } = [];

    public bool IsAtWill(string classIndex, string spellIndex) => AtWillSpells.Contains(ChoiceEffects.SpellKey(classIndex, spellIndex), StringComparer.Ordinal);

    public IReadOnlyDictionary<string, int> AbilityModifiers => Abilities.ToDictionary(a => a.Key, a => a.Value.Modifier);

    public int Modifier(string ability) => Abilities[ability].Modifier;

    public int SpellSlotMax(int level) => level switch
    {
        SpellSlotState.PactLevel => PactMagic?.Slots ?? 0,
        >= 1 and <= 9 => SpellSlotsMax[level - 1],
        _ => 0,
    };

    public IReadOnlyList<SpellcastingValue> PreparingClasses => [.. Spellcasting.Where(s => s.PreparesSpells)];

    public bool IsOverridden(string field) => OverriddenFields.Contains(field, StringComparer.Ordinal);
}
