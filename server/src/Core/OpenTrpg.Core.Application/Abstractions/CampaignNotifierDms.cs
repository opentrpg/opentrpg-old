using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.Abstractions;

public static class CampaignNotifierDms
{
    public static async Task NotifyDmsAsync(this ICampaignNotifier notifier, ICampaignRepository campaigns, CampaignEvent e, CancellationToken cancellationToken = default)
    {
        var dms = (await campaigns.ListMembersAsync(e.CampaignId, cancellationToken))
            .Where(m => Enum.TryParse<CampaignRole>(m.Role, out var role) && role.IsAtLeast(CampaignRole.DM))
            .Select(m => m.UserId)
            .ToList();
        await notifier.NotifyUsersAsync(dms, e, cancellationToken);
    }
}
