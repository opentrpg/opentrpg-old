using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public interface IPartyStashRepository
{
    Task<IReadOnlyList<PartyStashItem>> ListByCampaignAsync(Guid campaignId, CancellationToken cancellationToken = default);

    Task<PartyStashItem?> GetAsync(Guid id, CancellationToken cancellationToken = default);

    void Add(PartyStashItem item);

    void Remove(PartyStashItem item);
}
