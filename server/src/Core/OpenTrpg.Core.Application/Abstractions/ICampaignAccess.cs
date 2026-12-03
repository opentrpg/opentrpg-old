using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.Abstractions;

public interface ICampaignAccess
{
    Task<CampaignRole?> GetRoleAsync(Guid campaignId, Guid userId, CancellationToken cancellationToken = default);

    Task<CampaignRole> RequireAsync(Guid campaignId, Guid userId, CampaignRole minimumRole, CancellationToken cancellationToken = default);
}
