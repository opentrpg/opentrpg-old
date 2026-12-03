using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record ItemEffectDto(string ItemName, string Kind, string? Target, int Value);

public sealed record CharacterSheetDto(
    IReadOnlyDictionary<string, AbilityDto> Abilities,
    int TotalLevel,
    int ProficiencyBonus,
    IReadOnlyDictionary<string, SavingThrowDto> SavingThrows,
    IReadOnlyList<SheetSkillDto> Skills,
    int PassivePerception,
    int Initiative,
    int ArmorClass,
    int Speed,
    int HitPointsMax,
    IReadOnlyList<HitDiceDto> HitDice,
    IReadOnlyList<SpellcastingDto> Spellcasting,
    int? PactSlotLevel,
    IReadOnlyList<string> OverriddenFields,
    IReadOnlyList<ItemEffectDto> ItemEffects,
    IReadOnlyDictionary<string, ValueBreakdownDto> Breakdowns)
{
    public IReadOnlyList<ResistanceDto> Resistances { get; init; } = [];

    public BreathWeaponValueDto? BreathWeapon { get; init; }

    public IReadOnlyList<DefenseDto> Immunities { get; init; } = [];

    public IReadOnlyList<DefenseDto> ConditionImmunities { get; init; } = [];

    public IReadOnlyList<DefenseDto> LostSavingThrows { get; init; } = [];

    public IReadOnlyList<DefenseDto> LostSkills { get; init; } = [];

    public IReadOnlyList<ClassSaveDcDto> ClassSaveDcs { get; init; } = [];

    public int PassiveInvestigation { get; init; }

    public int PassiveInsight { get; init; }

    public IReadOnlyDictionary<string, int> AbilityMaxScores { get; init; } = new Dictionary<string, int>();

    public string Size { get; init; } = string.Empty;

    public string? SizeSource { get; init; }

    public IReadOnlyDictionary<string, Catalog.SpeedDto> Speeds { get; init; } = new Dictionary<string, Catalog.SpeedDto>();

    public int DeathSaveFailuresToDie { get; init; } = 3;

    public string? DeathSaveFailuresSource { get; init; }

    public bool RecoversAllHitDice { get; init; }

    public string? HitDiceRecoverySource { get; init; }

    public IReadOnlyDictionary<string, SenseDto> Senses { get; init; } = new Dictionary<string, SenseDto>();

    public int AttacksPerAction { get; init; } = 1;

    public string? AttacksPerActionSource { get; init; }

    public IReadOnlyList<SheetTriggerDto> Triggers { get; init; } = [];
}

public sealed record SenseDto(int Value, ValueBreakdownDto Breakdown);

public sealed record SheetTriggerEffectDto(string Kind, string Text, string? Dice)
{
    public string? Table { get; init; }

    public string? Expr { get; init; }

    public int? Min { get; init; }

    public int? Max { get; init; }

    public string? CompareOp { get; init; }

    public int? CompareValue { get; init; }

    public string? Resource { get; init; }

    public int? Amount { get; init; }

    public static SheetTriggerEffectDto From(SheetTriggerEffect e) => new(e.Kind.ToString(), e.Text, e.Dice)
    {
        Table = e.Table,
        Expr = e.Expr,
        Min = e.Min,
        Max = e.Max,
        CompareOp = e.CompareOp,
        CompareValue = e.CompareValue,
        Resource = e.Resource,
        Amount = e.Amount,
    };
}

public sealed record SheetTriggerDto(string Source, string WhenText, int? NaturalMax, string? Roll, string? Against, IReadOnlyList<SheetTriggerEffectDto> Effects)
{
    public string Event { get; init; } = string.Empty;

    public int? MinSlotLevel { get; init; }

    public static SheetTriggerDto From(SheetTrigger t) =>
        new(t.Source, t.WhenText, t.NaturalMax, t.Roll?.ToString(), t.Against?.ToString(), [.. t.Effects.Select(SheetTriggerEffectDto.From)])
        {
            Event = t.Event,
            MinSlotLevel = t.MinSlotLevel,
        };
}

public sealed record DefenseDto(string Type, string Source, string Label);

public sealed record ClassSaveDcDto(string ClassIndex, string Name, string Ability, int Dc, string BreakdownKey);

public sealed record ResistanceDto(string DamageType, string Source, string Label);

public sealed record BreathWeaponValueDto(string Name, string Source, string DamageType, string Dice, string SaveAbility, string Area, int Dc);
