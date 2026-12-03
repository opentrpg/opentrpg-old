using OpenTrpg.Core.Application.Abstractions.Persistence;

namespace OpenTrpg.Core.Application.Campaigns;

public sealed class ListMyCampaignsHandler(ICampaignRepository campaigns)
{
    public Task<IReadOnlyList<CampaignSummaryDto>> HandleAsync(Guid currentUserId, CancellationToken cancellationToken = default) =>
        campaigns.ListSummariesForUserAsync(currentUserId, cancellationToken);
}
