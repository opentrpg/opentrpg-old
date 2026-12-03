using OpenTrpg.Core.Domain.Maps;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public interface IMapRepository
{
    Task<IReadOnlyList<Map>> ListByCampaignAsync(Guid campaignId, bool playersOnly, CancellationToken cancellationToken = default);

    Task<Map?> GetWithPinsAsync(Guid id, CancellationToken cancellationToken = default);

    Task<int> MaxSortOrderAsync(Guid campaignId, CancellationToken cancellationToken = default);

    void Add(Map map);

    void Remove(Map map);
}
