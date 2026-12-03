using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Abstractions;

public sealed record TrackingChange(Dnd5eCharacter Character, int BaseVersion, TrackingValues Before);

public interface ITrackingChanges
{
    TrackingChange? Take(Guid characterId);
}
