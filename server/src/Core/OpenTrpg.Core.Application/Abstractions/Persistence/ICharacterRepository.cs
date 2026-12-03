using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public sealed record CharacterOwnership(Guid CampaignId, Guid? OwnerUserId);

public interface ICharacterRepository
{
    Task<CharacterOwnership?> GetOwnershipAsync(Guid id, CancellationToken cancellationToken = default);

    Task<Character?> GetWithDetailsAsync(Guid id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<Character>> ListByCampaignAsync(Guid campaignId, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<Character>> ListActiveAsync(Guid campaignId, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<CharacterItem>> ListEquippedItemsAsync(IReadOnlyCollection<Guid> characterIds, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<string>> ListNamesOwnedByAsync(Guid campaignId, Guid ownerUserId, CancellationToken cancellationToken = default);

    void Add(Character character);

    void Remove(Character character);
}
