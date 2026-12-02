using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

/// <summary>
/// Combat tracking changes, applied without approval by <see cref="Character.ApplyCombatUpdate"/>.
/// Null fields are left unchanged; <see cref="Conditions"/> replaces the whole list when given.
/// </summary>
public sealed record CombatUpdate
{
    public int? HitPointsCurrent { get; init; }

    public int? TemporaryHitPoints { get; init; }

    public int? DeathSaveSuccesses { get; init; }

    public int? DeathSaveFailures { get; init; }

    public int? ExhaustionLevel { get; init; }

    public IReadOnlyList<CharacterCondition>? Conditions { get; init; }

    /// <summary>Clients before the points: true keeps at least one inspiration point, false clears them.</summary>
    public bool? Inspiration { get; init; }

    /// <summary>Inspiration points (spent for advantage); wins over <see cref="Inspiration"/>.</summary>
    public int? InspirationPoints { get; init; }

    /// <summary>Desperation points, the DM's opposite of inspiration (spent for disadvantage).</summary>
    public int? DesperationPoints { get; init; }

    /// <summary>
    /// Spell to concentrate on again (an undo of damage that ended the concentration restores it in the same
    /// write). Null leaves the concentration unchanged; the character must keep more than 0 hit points.
    /// </summary>
    public string? ConcentratingOnSpellIndex { get; init; }
}
