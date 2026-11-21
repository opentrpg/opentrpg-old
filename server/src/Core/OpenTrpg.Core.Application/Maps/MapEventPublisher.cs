using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Maps;

namespace OpenTrpg.Core.Application.Maps;

/// <summary>
/// Publishes <see cref="CampaignEventTypes.MapUpdated"/> and <see cref="CampaignEventTypes.MapFogUpdated"/>
/// (ADR 0006, ADR 0011) after <c>SaveChanges</c>. When players cannot see the change (a DM-only map, or a
/// DM-only pin), only the DMs and the Owner receive it, one by one; otherwise the whole campaign does.
/// </summary>
public sealed class MapEventPublisher(ICampaignNotifier notifier, ICampaignRepository campaigns)
{
    public async Task MapUpdatedAsync(Map map, DateTimeOffset at, CancellationToken cancellationToken, bool playersSee = true) =>
        await notifier.MapUpdatedAsync(map.CampaignId, map.Id, await AudienceAsync(map.CampaignId, playersSee && map.Visibility == ContentVisibility.Players, cancellationToken), at, cancellationToken);

    /// <summary>For changes that may have flipped the visibility: players hear about it if they could see the map before or after.</summary>
    public async Task MapUpdatedAsync(Guid campaignId, Guid mapId, bool playersSee, DateTimeOffset at, CancellationToken cancellationToken) =>
        await notifier.MapUpdatedAsync(campaignId, mapId, await AudienceAsync(campaignId, playersSee, cancellationToken), at, cancellationToken);

    public async Task FogUpdatedAsync(Map map, DateTimeOffset at, CancellationToken cancellationToken) =>
        await notifier.MapFogUpdatedAsync(map.CampaignId, map.Id, await AudienceAsync(map.CampaignId, map.Visibility == ContentVisibility.Players, cancellationToken), at, cancellationToken);

    /// <summary>null = whole campaign; otherwise the DMs and the Owner.</summary>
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
