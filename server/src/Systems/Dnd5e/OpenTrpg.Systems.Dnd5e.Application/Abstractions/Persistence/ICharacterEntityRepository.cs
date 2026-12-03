using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

public interface ICharacterEntityRepository
{
    Task<CharacterEntity?> GetAsync(Guid entityId, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<CharacterEntity>> ListByOwnersAsync(IReadOnlyCollection<Guid> characterIds, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<CharacterEntity>> ListByCampaignAsync(Guid campaignId, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<CharacterEntityOccupant>> ListOccupantsAsync(IReadOnlyCollection<Guid> entityIds, CancellationToken cancellationToken = default);

    Task<CharacterEntityOccupant?> GetOccupancyAsync(Guid characterId, CancellationToken cancellationToken = default);

    void Add(CharacterEntity entity);

    void Remove(CharacterEntity entity);

    void Add(CharacterEntityOccupant occupant);

    void Remove(CharacterEntityOccupant occupant);
}
