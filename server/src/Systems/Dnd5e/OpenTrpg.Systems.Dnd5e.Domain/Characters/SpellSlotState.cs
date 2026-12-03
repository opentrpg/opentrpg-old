using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed class SpellSlotState
{
    public const int PactLevel = 0;

    private SpellSlotState()
    {
    }

    public Guid Id { get; init; } = Guid.NewGuid();

    public Guid CharacterId { get; private set; }

    public int Level { get; private set; }

    public int Used { get; private set; }

    internal static SpellSlotState Create(Guid characterId, int level) => new() { CharacterId = characterId, Level = level };

    internal void SetUsed(int used) => Used = used;
}
