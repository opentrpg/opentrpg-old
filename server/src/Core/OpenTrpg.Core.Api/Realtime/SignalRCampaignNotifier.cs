using OpenTrpg.Core.Application.Abstractions;
using Microsoft.AspNetCore.SignalR;

namespace OpenTrpg.Core.Api.Realtime;

public sealed class SignalRCampaignNotifier(
    IHubContext<CampaignHub> hub,
    CampaignEventLog log,
    ConnectionTracker tracker,
    IDateTimeProvider clock,
    ILogger<SignalRCampaignNotifier> logger) : ICampaignNotifier
{
    public async Task PublishAsync(CampaignEvent e, CampaignAudience audience, CancellationToken cancellationToken = default)
    {
        var stream = log.Stream(e.CampaignId);
        await stream.Gate.WaitAsync(CancellationToken.None);
        try
        {
            var seq = log.Append(stream, e, audience);
            var joined = tracker.JoinedTo(e.CampaignId);
            var sent = new Dictionary<string, long>();
            foreach (var (connectionId, userId) in joined)
            {
                long? prev = stream.Sent.TryGetValue(connectionId, out var last) ? last : null;
                if (audience.Reaches(userId))
                {
                    await SendAsync(connectionId, HubEvent.From(e, seq, prev, userId));
                    sent[connectionId] = seq;
                }
                else if (prev is { } kept)
                {
                    sent[connectionId] = kept;
                }
            }

            stream.Sent = sent;
            foreach (var userId in audience.Users.Distinct())
            {
                foreach (var connectionId in tracker.ConnectionsOf(userId).Where(id => !sent.ContainsKey(id)))
                {
                    await SendAsync(connectionId, HubEvent.From(e, seq, null, userId));
                }
            }
        }
        finally
        {
            stream.Gate.Release();
        }
    }

    public async Task<long> JoinAsync(Guid campaignId, Guid userId, string connectionId, long? lastSeq, CancellationToken cancellationToken)
    {
        var stream = log.Stream(campaignId);
        await stream.Gate.WaitAsync(cancellationToken);
        try
        {
            if (lastSeq is { } since)
            {
                await ReplayAsync(stream, campaignId, userId, connectionId, since);
            }

            tracker.MarkJoined(userId, connectionId, campaignId);
            stream.Sent[connectionId] = stream.Seq;
            return stream.Seq;
        }
        finally
        {
            stream.Gate.Release();
        }
    }

    private async Task ReplayAsync(CampaignStream stream, Guid campaignId, Guid userId, string connectionId, long since)
    {
        if (log.Replay(stream, since, userId) is not { } missed)
        {
            await SendAsync(connectionId, HubEvent.Gap(campaignId, stream.Seq, clock.UtcNow));
            return;
        }

        var prev = since;
        foreach (var logged in missed)
        {
            await SendAsync(connectionId, HubEvent.From(logged.Event, logged.Seq, prev, userId));
            prev = logged.Seq;
        }
    }

    private async Task SendAsync(string connectionId, HubEvent e)
    {
        try
        {
            await hub.Clients.Client(connectionId).SendAsync(CampaignGroups.EventMethod, e);
        }
        catch (Exception exception)
        {
            logger.LogWarning(exception, "Could not send the realtime event {EventType} to the connection {ConnectionId}.", e.Type, connectionId);
        }
    }
}
