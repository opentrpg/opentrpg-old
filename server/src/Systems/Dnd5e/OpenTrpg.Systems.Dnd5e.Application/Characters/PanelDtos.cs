using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record PanelDto(string ClassIndex, string? SubclassIndex, int Level, IReadOnlyList<PanelRowDto> Rows);

public sealed record PanelRowDto(string Id, string Kind, string? Feature, string? ActionKind, string? Icon)
{
    public string? Label { get; init; }

    public string? Text { get; init; }

    public string? Resource { get; init; }

    public UsesDto? Uses { get; init; }

    public object? Spend { get; init; }

    public IReadOnlyList<string>? Targets { get; init; }

    public string? Die { get; init; }

    public string? Bonus { get; init; }

    public bool Crit { get; init; }

    public PanelCostDto? Cost { get; init; }

    public IReadOnlyList<PanelEffectDto>? Effects { get; init; }

    public IReadOnlyDictionary<string, string>? Values { get; init; }

    public IReadOnlyDictionary<string, string>? ValueLabels { get; init; }

    public UsesDto? CostUses { get; init; }

    public string? Source { get; init; }

    public string? Filter { get; init; }

    public IReadOnlyList<PanelItemDto>? Items { get; init; }

    public bool Available { get; init; } = true;

    public bool Active { get; init; }

    public string? TargetName { get; init; }

    public IReadOnlyList<int>? Rolls { get; init; }

    public bool? RollsPending { get; init; }

    public IReadOnlyList<PanelCastLevelDto>? Levels { get; init; }

    public int? FromLevel { get; init; }
}

public sealed record PanelCastLevelDto(int Level, int HitPoints);

public sealed record PanelCostDto(string Resource, int Amount);

public sealed record PanelItemDto(string Id, string Name, string? Detail)
{
    public bool? Prepared { get; init; }

    public IReadOnlyList<string>? Description { get; init; }
}

public sealed record PanelEffectDto(string Kind)
{
    public string? Resource { get; init; }

    public int? Amount { get; init; }

    public string? Expr { get; init; }

    public int? Min { get; init; }

    public int? Max { get; init; }

    public string? Target { get; init; }

    public string? From { get; init; }

    public string? To { get; init; }

    public IReadOnlyDictionary<int, int>? Table { get; init; }

    public int? Budget { get; init; }

    public int? MaxSlotLevel { get; init; }

    public string? Label { get; init; }

    public bool Crit { get; init; }

    public string? CompareOp { get; init; }

    public int? CompareValue { get; init; }

    public string? Key { get; init; }

    public int? Rounds { get; init; }

    public string? EndsOn { get; init; }

    public string? Spell { get; init; }

    public string? Dice { get; init; }

    public string? BaseDice { get; init; }

    public string? DicePerLevel { get; init; }

    public int? Cap { get; init; }

    public string? BonusVs { get; init; }

    public IReadOnlyList<PanelStateModifierDto>? Modifiers { get; init; }
}

public sealed record PanelStateModifierDto(string Kind, int Value, string? ConditionText);

public sealed record PanelActionParams(int? Amount, int? Value, int? SlotLevel, IReadOnlyList<int>? SlotLevels, string? Target, bool End = false, Guid? TargetCharacterId = null, string? Name = null);

public sealed record PanelActionRequest(string ClassIndex, string Row, PanelActionParams? Params);

public sealed record PanelEffectResultDto(string Kind)
{
    public string? Dice { get; init; }

    public string? Target { get; init; }

    public int? Value { get; init; }

    public bool? Success { get; init; }

    public Guid? TargetCharacterId { get; init; }

    public string? Key { get; init; }

    public int? Total { get; init; }
}

public sealed record PanelActionResultDto(CharacterDetailDto Character, IReadOnlyList<PanelEffectResultDto> Results);
