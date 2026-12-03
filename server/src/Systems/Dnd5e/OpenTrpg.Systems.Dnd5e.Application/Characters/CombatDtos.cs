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
}

public sealed record PowerAttackDto(int AttackPenalty, int DamageBonus, string Source);

public sealed record QuickConsumableDto(Guid ItemId, string Name, int Quantity, int? Charges);

public sealed record ClassPanelDto(string ClassIndex, int Level, object Data);

public sealed record OnceSinceLongRestDto(string? Key, string Name, bool Used);

public sealed record CombatSummaryDto(
    IReadOnlyList<AttackDto> Attacks,
    IReadOnlyList<SpellSlotDto> SpellSlots,
    SpellSlotDto? PactSlots,
    IReadOnlyList<CharacterResourceDto> Resources,
    IReadOnlyList<QuickConsumableDto> QuickConsumables,
    IReadOnlyList<ClassPanelDto> ClassPanels,
    IReadOnlyList<OnceSinceLongRestDto> OnceSinceLongRest)
{
    public IReadOnlyList<PanelDto> Panels { get; init; } = [];
}

public sealed record UsesDto(int Max, int Used);

public sealed record BarbarianPanelData(int RageDamageBonus, UsesDto RageUses, bool RecklessAttack, int BrutalCriticalDice, int UnarmoredDefenseAc);

public sealed record ArcaneRecoveryPanelDto(bool Used, int SlotLevelsRecoverable);

public sealed record WizardPanelData(IReadOnlyList<string> Spellbook, IReadOnlyList<string> Prepared, int PreparedMax, ArcaneRecoveryPanelDto ArcaneRecovery);

public sealed record DruidPanelData(ArcaneRecoveryPanelDto NaturalRecovery);

public sealed record LayOnHandsPanelDto(int Pool, int Used);

public sealed record SmiteSlotDto(int Level, int Available, string ExtraDice);

public sealed record DivineSmitePanelDto(IReadOnlyList<SmiteSlotDto> SlotsByLevel);

public sealed record PaladinPanelData(LayOnHandsPanelDto LayOnHands, DivineSmitePanelDto DivineSmite, UsesDto ChannelDivinity, int AuraRange);

public sealed record DivineSmiteResultDto(CharacterDetailDto Character, string DamageDice);
