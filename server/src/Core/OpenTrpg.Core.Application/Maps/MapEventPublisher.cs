using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Maps;

namespace OpenTrpg.Core.Application.Maps;

public sealed class MapEventPublisher(ICampaignNotifier notifier, ICampaignRepository campaigns)
{
    public async Task MapUpdatedAsync(Map map, DateTimeOffset at, CancellationToken cancellationToken, bool playersSee = true) =>
        await notifier.MapUpdatedAsync(map.CampaignId, map.Id, await AudienceAsync(map.CampaignId, playersSee && map.Visibility == ContentVisibility.Players, cancellationToken), at, cancellationToken);

    public async Task MapUpdatedAsync(Guid campaignId, Guid mapId, bool playersSee, DateTimeOffset at, CancellationToken cancellationToken) =>
        await notifier.MapUpdatedAsync(campaignId, mapId, await AudienceAsync(campaignId, playersSee, cancellationToken), at, cancellationToken);

    public async Task FogUpdatedAsync(Map map, DateTimeOffset at, CancellationToken cancellationToken) =>
        await notifier.MapFogUpdatedAsync(map.CampaignId, map.Id, await AudienceAsync(map.CampaignId, map.Visibility == ContentVisibility.Players, cancellationToken), at, cancellationToken);

    private async Task<IReadOnlyCollection<Guid>?> AudienceAsync(Guid campaignId, bool playersSee, CancellationToken cancellationToken)
    {
        if (playersSee)
        {
            return null;
        }

        var members = await campaigns.ListMembersAsync(campaignId, cancellationToken);
        return members
            .Where(m => Enum.TryParse<CampaignRole>(m.Role, out var role) && role.IsAtLeast(CampaignRole.DM))
            .Select(m => m.UserId)
            .ToList();
    }
}
