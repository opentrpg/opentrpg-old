using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.Campaigns;

public sealed class LeaveCampaignHandler(
    ICampaignAccess access,
    ICampaignRepository campaigns,
    IUnitOfWork unitOfWork,
    IRealtimeConnections realtime,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task HandleAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);

        var campaign = await campaigns.GetWithMembersAsync(campaignId, cancellationToken) ?? throw CampaignErrors.CampaignNotFound();
        campaign.Leave(currentUserId);
        await unitOfWork.SaveChangesAsync(cancellationToken);

        await realtime.RemoveFromCampaignAsync(currentUserId, campaignId, cancellationToken);
        await notifier.MembershipRemovedAsync(campaignId, currentUserId, clock.UtcNow, cancellationToken);
    }
}
