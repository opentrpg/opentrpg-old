namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record EntityAttackInfoDto(string Name, string? Range, IReadOnlyList<EntityDamageInfoDto> Damage)
{
    public string? OriginalName { get; init; }
}

public sealed record EntityDamageInfoDto(string Dice, string? Type);

public sealed record EntityStatBlockDto(
    IReadOnlyDictionary<string, int> Abilities,
    IReadOnlyList<string> DamageResistances,
    IReadOnlyList<string> DamageImmunities,
    IReadOnlyList<string> ConditionImmunities,
    IReadOnlyDictionary<string, int> Senses,
    IReadOnlyList<EntityAttackInfoDto> Attacks);

public sealed record EntityControlInfoDto(
    bool MoveWithoutAction,
    IReadOnlyList<EntityLabelDto> ConvertedActions,
    bool ReactionIsPilots,
    string? Attacks,
    IReadOnlyList<string> AttackAbilityChoices,
    string? Text);

public sealed record EntityOrderDto(
    IReadOnlyList<EntityLabelDto> Orders,
    int? FollowMaxDistance,
    string? Current,
    int? Distance,
    string? CurrentText,
    bool Active,
    string? Text);
