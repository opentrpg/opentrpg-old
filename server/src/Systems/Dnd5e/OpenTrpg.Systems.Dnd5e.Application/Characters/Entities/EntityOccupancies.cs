using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed class EntityOccupancies(ICharacterEntityRepository entities)
{
    public async Task<IReadOnlyDictionary<Guid, EntityOccupancyFacts>> FactsAsync(IEnumerable<Guid> characterIds, CancellationToken cancellationToken)
    {
        var result = new Dictionary<Guid, EntityOccupancyFacts>();
        foreach (var id in characterIds.Distinct())
        {
            if (await entities.GetOccupancyAsync(id, cancellationToken) is { } seat && await entities.GetAsync(seat.EntityId, cancellationToken) is { } entity)
            {
                result[id] = new EntityOccupancyFacts(entity.EntityKey, entity.Kind, seat.Role);
            }
        }

        return result;
    }
}
