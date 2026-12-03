using System.Text.Json.Serialization;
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

public sealed record AttackDto(
    Guid? ItemId,
    string Name,
    int AttackBonus,
    string Damage,
    string? DamageType,
    string? VersatileDamage,
    string? Range,
    IReadOnlyList<string> Properties,
    string? Notes,
    ValueBreakdownDto AttackBreakdown,
    ValueBreakdownDto DamageBreakdown)
{
    public int CriticalRange { get; init; } = 20;

    public string? CriticalRangeSource { get; init; }

    public IReadOnlyList<string> Warnings { get; init; } = [];

    public bool Natural { get; init; }

    public PowerAttackDto? PowerAttack { get; init; }

    public AttackModeDto? Mode { get; init; }

    public IReadOnlyList<AttackModeDto> Modes { get; init; } = [];

    public string? SwitchCost { get; init; }

    public string? SwitchText { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Source { get; init; }

    public string? OriginalName { get; init; }
}

public sealed record AttackModeDto(string Key, string Name)
{
    public string? OriginalName { get; init; }
}

public sealed record PowerAttackDto(int AttackPenalty, int DamageBonus, string Source);

public sealed record QuickConsumableDto(Guid ItemId, string Name, int Quantity, int? Charges)
{
    public ElementUsesDto? Uses { get; init; }
}

public sealed record OnceSinceLongRestDto(string? Key, string Name, bool Used);

public sealed record CombatSummaryDto(
    IReadOnlyList<AttackDto> Attacks,
    IReadOnlyList<SpellSlotDto> SpellSlots,
    SpellSlotDto? PactSlots,
    IReadOnlyList<CharacterResourceDto> Resources,
    IReadOnlyList<QuickConsumableDto> QuickConsumables,
    IReadOnlyList<OnceSinceLongRestDto> OnceSinceLongRest)
{
    public IReadOnlyList<PanelDto> Panels { get; init; } = [];

    public IReadOnlyList<CounterDto> Counters { get; init; } = [];

    public IReadOnlyList<CounterActionDto> CounterActions { get; init; } = [];

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Entities.EntityCombatDto? Entity { get; init; }
}

public sealed record UsesDto(int Max, int Used);
