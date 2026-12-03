using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record EntityOccupantDto(Guid CharacterId, string Name, string SeatKey, int SeatIndex, string Role, bool CoverFromOutside);

public sealed record EntitySeatDto(
    string Key,
    string Role,
    int Count,
    int Free,
    IReadOnlyList<string> Sizes,
    int? FromLevel,
    bool Available,
    string EnterCost,
    string EnterCostLabel,
    string ExitCost,
    string ExitCostLabel,
    bool CoverFromOutside,
    string? CoverText,
    IReadOnlyList<EntityOccupantDto> Occupants);

public sealed record EntitySharedDamageDto(string Role, string Fraction);

public sealed record EntityRepairsDto(string? QuickTime, string? QuickSpeedFraction, string? QuickLabel, bool ShortRestHitDice, string? ShortRestPerDie, bool LongRestFull);

public sealed record EntityReplacementDto(int Amount, string Currency, long Total, string TotalText, string? Text);

public sealed record CharacterEntityDto(
    Guid Id,
    Guid OwnerCharacterId,
    string Key,
    string Kind,
    string Name,
    string SourceIndex,
    string? FormIndex,
    int HitPointsCurrent,
    int HitPointsMax,
    int TemporaryHitPoints,
    int? ArmorClass,
    string? Size,
    IReadOnlyDictionary<string, int> Speeds,
    string Status,
    bool QuickRepair,
    string? StatusText,
    IReadOnlyList<string> Types,
    bool HealingExcluded,
    IReadOnlyList<EntitySeatDto> Seats,
    IReadOnlyList<EntitySharedDamageDto> SharedDamage,
    EntityRepairsDto Repairs,
    EntityReplacementDto? Replacement,
    bool CatalogMissing)
{
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public EntityStatBlockDto? StatBlock { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public EntityControlInfoDto? Control { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public EntityOrderDto? Order { get; init; }

    public IReadOnlyList<EntitySlotDto> Slots { get; init; } = [];

    public IReadOnlyList<EntitySlotLimitDto> SlotLimits { get; init; } = [];

    public string? ChangeWindow { get; init; }

    public bool SlotWindowOpen { get; init; }

    public IReadOnlyList<EntityToggleDto> Toggles { get; init; } = [];

    public IReadOnlyList<EntityUpgradeDto> Upgrades { get; init; } = [];

    public EntityPermissionsDto Permissions { get; init; } = EntityPermissionsDto.None;

    public string? OriginalName { get; init; }
}

public sealed record EntityFormChoiceDto(string Index, string Name);

public sealed record EntityGrantDto(string Key, string Kind, string Name, string SourceIndex, bool Created)
{
    public string? OriginalName { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<EntityFormChoiceDto>? Forms { get; init; }
}

public sealed record EntityOccupancyDto(
    Guid EntityId,
    Guid OwnerCharacterId,
    string SeatKey,
    int SeatIndex,
    string Role,
    bool CoverFromOutside,
    string? CoverText,
    CharacterEntityDto Entity)
{
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? AttackAbility { get; init; }
}

public sealed record EntityDamageShareDto(Guid CharacterId, int Amount, DamageOutcomeDto Outcome);

public sealed record EntityDamageOutcomeDto(Guid EntityId, int Damage, int Absorbed, int HitPointsCurrent, string Status, IReadOnlyList<EntityDamageShareDto> Shares);

public sealed record EntityDamageResultDto(CharacterEntityDto Entity, EntityDamageOutcomeDto Outcome);

public sealed record SeatMoveResultDto(CharacterDetailDto Character, string Cost, string CostLabel);

public sealed record EntityLabelDto(string Key, string Label);

public sealed record EntityCombatDto(
    Guid EntityId,
    string Name,
    string Kind,
    int AttacksPerAction,
    string AttacksLabel,
    string? AttackAbility,
    IReadOnlyList<string> AttackAbilityChoices,
    IReadOnlyList<EntityLabelDto> ConvertedActions,
    IReadOnlyList<string> Notes,
    bool SpellcastingSuspended);
