using System.Globalization;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record CompanionDamage(string Dice, string? Type);

public sealed record CompanionBeastAction(string Name, string Description, int? AttackBonus, IReadOnlyList<CompanionDamage> Damage, bool IsMultiattack);

public sealed record CompanionBeast(
    string Index,
    string Name,
    string Size,
    double ChallengeRating,
    int ArmorClass,
    int HitPoints,
    IReadOnlyDictionary<string, int> SavingThrows,
    IReadOnlyDictionary<string, int> Skills,
    IReadOnlyList<CompanionBeastAction> Actions)
{
    public IReadOnlyDictionary<string, int> Abilities { get; init; } = new Dictionary<string, int>();

    public int Modifier(string ability) => (int)Math.Floor((Abilities.GetValueOrDefault(ability, 10) - 10) / 2.0);
}

public sealed record CompanionContext(int CharacterLevel, Func<string, int> Modifier);

public sealed record CompanionAttack(
    string Name,
    string Description,
    ValueBreakdown? AttackBonus,
    IReadOnlyList<CompanionDamage> Damage,
    ValueBreakdown? DamageBonus,
    bool IsMultiattack);

public sealed record CompanionStatBlock(
    ValueBreakdown ArmorClass,
    ValueBreakdown HitPointsMax,
    IReadOnlyDictionary<string, ValueBreakdown> SavingThrows,
    IReadOnlyDictionary<string, ValueBreakdown> Skills,
    IReadOnlyList<CompanionAttack> Attacks);
