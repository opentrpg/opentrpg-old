using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Repositories;

internal sealed class CharacterEntityRepository(AppDbContext db) : ICharacterEntityRepository
{
    public Task<CharacterEntity?> GetAsync(Guid entityId, CancellationToken cancellationToken = default) =>
        db.Set<CharacterEntity>().FirstOrDefaultAsync(x => x.Id == entityId, cancellationToken);

    public async Task<IReadOnlyList<CharacterEntity>> ListByOwnersAsync(IReadOnlyCollection<Guid> characterIds, CancellationToken cancellationToken = default)
    {
        if (characterIds.Count == 0)
        {
            return [];
        }

        var ids = characterIds.ToList();
        return (await db.Set<CharacterEntity>().Where(x => ids.Contains(x.CharacterId)).ToListAsync(cancellationToken))
            .OrderBy(x => x.CreatedAt)
            .ThenBy(x => x.Id)
            .ToList();
    }

    public async Task<IReadOnlyList<CharacterEntity>> ListByCampaignAsync(Guid campaignId, CancellationToken cancellationToken = default) =>
        (await db.Set<CharacterEntity>().Where(x => x.CampaignId == campaignId).ToListAsync(cancellationToken))
            .OrderBy(x => x.CreatedAt)
            .ThenBy(x => x.Id)
            .ToList();

    public async Task<IReadOnlyList<CharacterEntityOccupant>> ListOccupantsAsync(IReadOnlyCollection<Guid> entityIds, CancellationToken cancellationToken = default)
    {
        if (entityIds.Count == 0)
        {
            return [];
        }

        var ids = entityIds.ToList();
        return await db.Set<CharacterEntityOccupant>().Where(x => ids.Contains(x.EntityId)).ToListAsync(cancellationToken);
    }

    public Task<CharacterEntityOccupant?> GetOccupancyAsync(Guid characterId, CancellationToken cancellationToken = default) =>
        db.Set<CharacterEntityOccupant>().FirstOrDefaultAsync(x => x.CharacterId == characterId, cancellationToken);

    public void Add(CharacterEntity entity) => db.Set<CharacterEntity>().Add(entity);

    public void Remove(CharacterEntity entity) => db.Set<CharacterEntity>().Remove(entity);

    public void Add(CharacterEntityOccupant occupant) => db.Set<CharacterEntityOccupant>().Add(occupant);

    public void Remove(CharacterEntityOccupant occupant) => db.Set<CharacterEntityOccupant>().Remove(occupant);
}
