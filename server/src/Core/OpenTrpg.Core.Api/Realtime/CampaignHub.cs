using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Infrastructure.Auth;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http.Connections.Features;
using Microsoft.AspNetCore.SignalR;
using OpenTrpg.Core.Api.Resources;

namespace OpenTrpg.Core.Api.Realtime;

public static class CampaignGroups
{
    public const string EventMethod = "campaignEvent";

    public static string Campaign(Guid campaignId) => $"campaign:{campaignId}";

    public static string User(Guid userId) => $"user:{userId}";
}

[Authorize]
public sealed class CampaignHub(ICampaignAccess access, IUserRepository users, ConnectionTracker tracker) : Hub
{
    public const string Path = "/hubs/campaign";

    public static string TooManyConnectionsMessage => Strings.HubTooManyConnections;

    public static string InactiveAccountMessage => Strings.HubInactiveAccount;

    public override async Task OnConnectedAsync()
    {
        var userId = CurrentUserId();
        if (await users.GetByIdAsync(userId, Context.ConnectionAborted) is not { IsActive: true })
        {
            throw new HubException(InactiveAccountMessage);
        }

        var transport = Context.Features.Get<IHttpTransportFeature>()?.TransportType.ToString();
        if (!tracker.TryRegister(userId, Context, transport))
        {
            throw new HubException(TooManyConnectionsMessage);
        }

        try
        {
            await Groups.AddToGroupAsync(Context.ConnectionId, CampaignGroups.User(userId));
            await base.OnConnectedAsync();
        }
        catch
        {
            tracker.Unregister(userId, Context.ConnectionId);
            throw;
        }
    }

    public override Task OnDisconnectedAsync(Exception? exception)
    {
        if (Context.User is { } user && Guid.TryParse(user.FindFirst(JwtClaimTypes.Subject)?.Value, out var userId))
        {
            tracker.Unregister(userId, Context.ConnectionId);
        }

        return base.OnDisconnectedAsync(exception);
    }

    public async Task JoinCampaign(Guid campaignId)
    {
        var userId = CurrentUserId();
        await EnsureMemberAsync(campaignId, userId);

        tracker.MarkJoined(userId, Context.ConnectionId, campaignId);
        await Groups.AddToGroupAsync(Context.ConnectionId, CampaignGroups.Campaign(campaignId), Context.ConnectionAborted);
        try
        {
            await EnsureMemberAsync(campaignId, userId);
        }
        catch (HubException)
        {
            await LeaveCampaign(campaignId);
            throw;
        }
    }

    public Task LeaveCampaign(Guid campaignId)
    {
        tracker.MarkLeft(CurrentUserId(), Context.ConnectionId, campaignId);
        return Groups.RemoveFromGroupAsync(Context.ConnectionId, CampaignGroups.Campaign(campaignId), Context.ConnectionAborted);
    }

    private async Task EnsureMemberAsync(Guid campaignId, Guid userId)
    {
        if (await access.GetRoleAsync(campaignId, userId, Context.ConnectionAborted) is null)
        {
            throw new HubException(Strings.HubNotCampaignMember);
        }
    }

    private Guid CurrentUserId() =>
        Context.User is { } user && Guid.TryParse(user.FindFirst(JwtClaimTypes.Subject)?.Value, out var id)
            ? id
            : throw new HubException(Strings.HubSessionInvalid);
}
