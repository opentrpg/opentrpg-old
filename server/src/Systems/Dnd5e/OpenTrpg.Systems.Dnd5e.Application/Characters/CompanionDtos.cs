namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record CompanionFeatureDto(
    string FeatureIndex,
    string FeatureName,
    string ClassIndex,
    int ClassLevel,
    CompanionCreaturesDto Creatures)
{
    public CompanionAbilityChoiceDto? AbilityChoice { get; init; }

    public IReadOnlyDictionary<string, string> Stats { get; init; } = new Dictionary<string, string>();

    public bool AbilityImprovements { get; init; }

    public IReadOnlyList<CompanionArchetypeDto> Archetypes { get; init; } = [];

    public CompanionGroupDto Group { get; init; } = new(1, null, null, null);

    public IReadOnlyList<CompanionFeatureTextDto> Features { get; init; } = [];

    public string? Turn { get; init; }

    public CompanionCommandDto? Command { get; init; }

    public IReadOnlyList<CompanionSharedDto> SharedPerRound { get; init; } = [];

    public CompanionWithoutOrdersDto? WithoutOrders { get; init; }

    public CompanionSpellChannelDto? SpellChannel { get; init; }
}

public sealed record CompanionCommandDto(string Cost, bool OncePerTurn);

public sealed record CompanionSharedDto(string Key, string Label, int Count, int Used, Guid? ResourceId);

public sealed record CompanionWithoutOrdersDto(IReadOnlyList<string> When, string Text, bool Active);

public sealed record CompanionSpellChannelDto(bool ExcludeTouch, string? Text);

public sealed record CompanionCreaturesDto(IReadOnlyList<string> Indexes, CompanionFilterDto? Filter, IReadOnlyList<CompanionCreatureDto> Options);

public sealed record CompanionFilterDto(IReadOnlyList<string> Types, double MaxChallengeRating, string MaxChallengeRatingText, IReadOnlyList<string> Sizes);

public sealed record CompanionAbilityChoiceDto(string Key, IReadOnlyList<string> From);

public sealed record CompanionArchetypeDto(string Key, string Name, IReadOnlyList<CompanionFeatureTextDto> Features)
{
    public string? OriginalName { get; init; }
}

public sealed record CompanionGroupDto(int MaxCount, string? MaxCountText, double? ChallengeBudget, string? ChallengeBudgetText);

public sealed record CompanionCreatureDto(string Index, string Name, string Type, string Size, double ChallengeRating, string ChallengeRatingText);

public sealed record CompanionFeatureTextDto(int Level, string Text);

public sealed record CompanionDamageDto(string Dice, string? Type);

public sealed record CompanionSaveDto(int Dc, string Ability);

public sealed record CompanionAttackDto(
    string Name,
    string Description,
    int? AttackBonus,
    ValueBreakdownDto? AttackBreakdown,
    IReadOnlyList<CompanionDamageDto> Damage,
    ValueBreakdownDto? DamageBreakdown,
    bool IsMultiattack)
{
    public CompanionSaveDto? Save { get; init; }

    public Catalog.CreatureUsageDto? Usage { get; init; }
}

public sealed record CompanionHitDiceDto(string Text, int Count, int Max, int? Rolled, int? RolledCount, bool Pending);

public sealed record CompanionImprovementsDto(int Earned, int Used);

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

    public string? Ability { get; init; }

    public string? Archetype { get; init; }

    public IReadOnlyDictionary<string, int> AbilityBonuses { get; init; } = new Dictionary<string, int>();

    public int? HitDiceRolled { get; init; }

    public CompanionHitDiceDto? HitDice { get; init; }

    public CompanionImprovementsDto? Improvements { get; init; }
}
