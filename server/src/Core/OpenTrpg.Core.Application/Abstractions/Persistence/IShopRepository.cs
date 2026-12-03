using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public interface IShopRepository
{
    Task<IReadOnlyList<Shop>> ListByCampaignAsync(Guid campaignId, bool openOnly, CancellationToken cancellationToken = default);

    Task<Shop?> GetWithItemsAsync(Guid id, CancellationToken cancellationToken = default);

    void Add(Shop shop);

    void Remove(Shop shop);
}
