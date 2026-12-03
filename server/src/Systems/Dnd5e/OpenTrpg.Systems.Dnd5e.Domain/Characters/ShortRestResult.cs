using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record HitDieRoll(string ClassIndex, int Die, int Roll, int Healing);

public sealed record ShortRestResult(IReadOnlyList<HitDieRoll> Rolls, int HitPointsRestored);
