using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record DamageResult(
    int Damage,
    int AbsorbedByTemporary,
    int HitPointsCurrent,
    string? ConcentratingOn,
    int? ConcentrationCheckDc,
    bool ConcentrationEnded)
{
    public FormDamage? Form { get; init; }
}

public sealed record FormDamage(Guid EntityId, int Absorbed, int HitPointsCurrent, bool Reverted, int Overflow);
