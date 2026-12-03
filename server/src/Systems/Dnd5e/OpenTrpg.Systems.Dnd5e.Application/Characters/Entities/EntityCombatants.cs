using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record CombatantEntityDto(Guid Id, string Name, int? ArmorClass, int HitPointsCurrent, int HitPointsMax, bool Cover, string Role, string Kind);

public sealed class EntityCombatants(EntityPlanner planner, ICharacterEntityRepository entities)
{
    public async Task CloseSlotWindowsAsync(IReadOnlyCollection<Guid> characterIds, DateTimeOffset now, CancellationToken cancellationToken)
    {
        foreach (var entity in await entities.ListByOwnersAsync(characterIds, cancellationToken))
        {
            if (entity.SlotWindowOpen)
            {
                entity.CloseSlotWindow(now);
            }
        }
    }

    public async Task<CombatantEntityDto?> ForAsync(Dnd5eCharacter character, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(character);
        var seat = await entities.GetOccupancyAsync(character.Id, cancellationToken);
        if (seat is null || await entities.GetAsync(seat.EntityId, cancellationToken) is not { } entity)
        {
            return null;
        }

        var owner = entity.CharacterId == character.Id ? character : await planner.OwnerAsync(entity, cancellationToken);
        var view = await planner.ViewAsync(entity, owner, cancellationToken);
        var cover = view.Rule?.Seat(seat.SeatKey)?.CoverFromOutside ?? false;
        return new CombatantEntityDto(
            entity.Id, entity.Name, view.ArmorClass, entity.CurrentWithin(view.HitPointsMax), view.HitPointsMax, cover,
            EntityViews.Name(seat.Role), EntityViews.Name(entity.Kind));
    }
}
