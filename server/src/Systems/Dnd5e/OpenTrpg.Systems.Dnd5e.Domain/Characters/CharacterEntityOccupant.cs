using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed class CharacterEntityOccupant : EntityBase
{
    private CharacterEntityOccupant()
    {
    }

    public Guid EntityId { get; private set; }

    public Guid CharacterId { get; private set; }

    public string SeatKey { get; private set; } = string.Empty;

    public int SeatIndex { get; private set; }

    public SeatRole Role { get; private set; }

    public DateTimeOffset EnteredAt { get; private set; }

    public static CharacterEntityOccupant Seat(Guid entityId, Guid characterId, EntitySeatRule seat, int seatIndex, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(seat);
        return new CharacterEntityOccupant
        {
            Id = Guid.NewGuid(),
            EntityId = entityId,
            CharacterId = characterId,
            SeatKey = seat.Key,
            SeatIndex = seatIndex,
            Role = seat.Role,
            EnteredAt = now,
            CreatedAt = now,
        };
    }

    public static int FreeIndex(EntitySeatRule seat, IEnumerable<CharacterEntityOccupant> occupants)
    {
        ArgumentNullException.ThrowIfNull(seat);
        var taken = occupants.Where(o => o.SeatKey == seat.Key).Select(o => o.SeatIndex).ToHashSet();
        return Enumerable.Range(0, Math.Max(0, seat.Count)).Where(i => !taken.Contains(i)).DefaultIfEmpty(-1).First();
    }
}
