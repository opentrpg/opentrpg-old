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

public sealed record CompanionFeatureDto(
    string FeatureIndex,
    string FeatureName,
    string ClassIndex,
    int ClassLevel,
    double MaxChallengeRating,
    string MaxChallengeRatingText,
    IReadOnlyList<string> Sizes,
    string HitPoints,
    bool ProficiencyBonusFromCharacter,
    bool AttackBonusFromCharacter)
{
    public IReadOnlyList<string> CreatureIndexes { get; init; } = [];

    public IReadOnlyList<CompanionCreatureDto> Creatures { get; init; } = [];

    public int MaxCount { get; init; } = 1;

    public double? ChallengeBudget { get; init; }

    public string? ChallengeBudgetText { get; init; }

    public CompanionBonusesDto? Bonuses { get; init; }

    public IReadOnlyList<CompanionFeatureTextDto> Features { get; init; } = [];
}

public sealed record CompanionCreatureDto(string Index, string Name, string Type, string Size, double ChallengeRating, string ChallengeRatingText);

public sealed record CompanionBonusesDto(string? ArmorClass, string? SavingThrows, string? Attack, string? Damage);

public sealed record CompanionFeatureTextDto(int Level, string Text);

public sealed record CompanionDamageDto(string Dice, string? Type);

public sealed record CompanionAttackDto(
    string Name,
    string Description,
    int? AttackBonus,
    ValueBreakdownDto? AttackBreakdown,
    IReadOnlyList<CompanionDamageDto> Damage,
    ValueBreakdownDto? DamageBreakdown,
    bool IsMultiattack);

public sealed record CharacterCompanionDto(
    Guid Id,
    string BeastIndex,
    string BeastName,
    string Name,
    string Size,
    string ChallengeRatingText,
    int HitPointsCurrent,
    int HitPointsMax,
    int? HitPointsMaxOverride,
    int ArmorClass,
    IReadOnlyDictionary<string, Catalog.SpeedDto> Speeds,
    IReadOnlyDictionary<string, int> Abilities,
    IReadOnlyDictionary<string, int> SavingThrows,
    IReadOnlyDictionary<string, int> Skills,
    IReadOnlyDictionary<string, string> Senses,
    int PassivePerception,
    IReadOnlyList<Catalog.CreatureTraitDto> Traits,
    IReadOnlyList<CompanionAttackDto> Attacks,
    IReadOnlyDictionary<string, ValueBreakdownDto> Breakdowns,
    bool BeastMissing)
{
    public string Type { get; init; } = Catalog.CreatureDto.BeastType;

    public IReadOnlyList<CompanionFeatureTextDto> Features { get; init; } = [];
}
