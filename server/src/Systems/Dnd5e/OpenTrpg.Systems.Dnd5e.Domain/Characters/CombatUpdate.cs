using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record CombatUpdate
{
    public int? HitPointsCurrent { get; init; }

    public int? TemporaryHitPoints { get; init; }

    public int? DeathSaveSuccesses { get; init; }

    public int? DeathSaveFailures { get; init; }

    public int? ExhaustionLevel { get; init; }

    public IReadOnlyList<CharacterCondition>? Conditions { get; init; }

    public bool? Inspiration { get; init; }

    public int? InspirationPoints { get; init; }

    public int? DesperationPoints { get; init; }

    public string? ConcentratingOnSpellIndex { get; init; }
}
