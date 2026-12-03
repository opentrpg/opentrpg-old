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

public sealed record Dnd5eCharacterDetailDto
{
    public required string? RaceIndex { get; init; }

    public required string? RaceName { get; init; }

    public required string? SubraceIndex { get; init; }

    public required string? SubraceName { get; init; }

    public required string? BackgroundIndex { get; init; }

    public required string? BackgroundName { get; init; }

    public bool RaceCatalogMissing { get; init; }

    public bool BackgroundCatalogMissing { get; init; }

    public bool CatalogMissing { get; init; }

    public required string? Alignment { get; init; }

    public required bool ApplyRacialBonuses { get; init; }

    public required string HpMode { get; init; }

    public required int BaseStr { get; init; }

    public required int BaseDex { get; init; }

    public required int BaseCon { get; init; }

    public required int BaseInt { get; init; }

    public required int BaseWis { get; init; }

    public required int BaseCha { get; init; }

    public required int HitPointsCurrent { get; init; }

    public required int TemporaryHitPoints { get; init; }

    public required int DeathSaveSuccesses { get; init; }

    public required int DeathSaveFailures { get; init; }

    public bool IsDead { get; init; }

    public required int ExhaustionLevel { get; init; }

    public required IReadOnlyList<CharacterConditionDto> Conditions { get; init; }

    public required string? ConcentratingOnSpellIndex { get; init; }

    public required bool Inspiration { get; init; }

    public int InspirationPoints { get; init; }

    public int InspirationMax { get; init; } = 1;

    public int? HeightInches { get; init; }

    public int? WeightPounds { get; init; }

    public required string PersonalityTraits { get; init; }

    public required string Ideals { get; init; }

    public required string Bonds { get; init; }

    public required string Flaws { get; init; }

    public required IReadOnlyDictionary<string, int> HitDiceUsed { get; init; }

    public required string BackgroundDetail { get; init; }

    public required IReadOnlyList<CharacterClassDto> Classes { get; init; }

    public required IReadOnlyList<CharacterProficiencyDto> Proficiencies { get; init; }

    public required IReadOnlyList<CharacterSpellDto> Spells { get; init; }

    public required IReadOnlyList<CharacterOverrideDto> Overrides { get; init; }

    public required IReadOnlyList<CharacterResourceDto> Resources { get; init; }

    public required IReadOnlyList<SpellSlotDto> SpellSlots { get; init; }

    public required CharacterSheetDto Sheet { get; init; }

    public required InventoryDto Inventory { get; init; }

    public required CombatSummaryDto Combat { get; init; }

    public IReadOnlyList<CounterDto> Counters => Combat.Counters;

    public PendingRestDto? PendingRest { get; init; }

    public int? PendingLevelUpTo { get; init; }

    public bool SpellPreparationPending { get; init; }

    public string? SpellPreparationReason { get; init; }

    public IReadOnlyList<InvalidChoiceDto> InvalidChoices { get; init; } = [];

    public bool RestRollsPending { get; init; }

    public IReadOnlyList<CharacterChoiceDto> Choices { get; init; } = [];

    public IReadOnlyList<CharacterFeatDto> Feats { get; init; } = [];

    public IReadOnlyList<CharacterFeatureDto> Features { get; init; } = [];

    public IReadOnlyList<CharacterOptionCostDto> OptionCosts { get; init; } = [];

    public CharacterCompanionDto? Companion { get; init; }

    public IReadOnlyList<CharacterCompanionDto> Companions { get; init; } = [];

    public IReadOnlyList<Items.CharacterItemEnhancementDto> ItemEnhancements { get; init; } = [];

    public Items.ItemEnhancementFeatureDto? ItemEnhancementFeature { get; init; }

    public IReadOnlyList<Items.CharacterGraftDto> Grafts { get; init; } = [];

    public CompanionFeatureDto? CompanionFeature { get; init; }

    public bool CompanionPending { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<Entities.CharacterEntityDto>? Entities { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<Entities.EntityGrantDto>? EntityGrants { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public Entities.EntityOccupancyDto? Occupancy { get; init; }
}
