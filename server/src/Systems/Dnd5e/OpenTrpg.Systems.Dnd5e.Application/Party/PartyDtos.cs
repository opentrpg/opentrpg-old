using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;

namespace OpenTrpg.Systems.Dnd5e.Application.Party;

public sealed record PartyMemberDto(
    Guid Id,
    string Name,
    Guid? OwnerUserId,
    string? OwnerDisplayName,
    string? PortraitUrl,
    IReadOnlyList<CharacterClassSummaryDto> Classes,
    int Level,
    int HitPointsCurrent,
    int HitPointsMax,
    int TemporaryHitPoints,
    int ArmorClass,
    int Initiative,
    int PassivePerception,
    int Speed,
    IReadOnlyList<CharacterConditionDto> Conditions,
    int ExhaustionLevel,
    int DeathSaveSuccesses,
    int DeathSaveFailures,
    string? ConcentratingOnSpellIndex,
    bool Inspiration,
    IReadOnlyList<SpellSlotDto> SpellSlots,
    SpellSlotDto? PactSlots,
    PendingRestDto? PendingRest,
    int? PendingLevelUpTo,
    bool SpellPreparationPending = false,
    string? SpellPreparationReason = null,
    int InspirationPoints = 0,
    int? DesperationPoints = null,
    int InspirationMax = 1,
    int? DesperationMax = null);

public sealed record PartyDto(IReadOnlyList<PartyMemberDto> Characters)
{
    public IReadOnlyList<DamageOutcomeDto> Damage { get; init; } = [];
}
