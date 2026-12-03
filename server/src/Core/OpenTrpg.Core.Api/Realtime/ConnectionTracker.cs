using OpenTrpg.Core.Application.Abstractions;
using Microsoft.AspNetCore.SignalR;
using Microsoft.Extensions.Options;

namespace OpenTrpg.Core.Api.Realtime;

public sealed record RealtimeStatusDto(int Connections, string? Transport);

public sealed class ConnectionTracker(
    IOptions<RealtimeOptions> options,
    ILogger<ConnectionTracker> logger) : IRealtimeConnections
{
    private readonly Lock _gate = new();
    private readonly Dictionary<Guid, Dictionary<string, TrackedConnection>> _byUser = [];
    private long _sequence;

    public bool TryRegister(Guid userId, HubCallerContext context, string? transport)
    {
        lock (_gate)
        {
            if (!_byUser.TryGetValue(userId, out var connections))
            {
                connections = [];
                _byUser[userId] = connections;
            }

            if (connections.Count >= options.Value.MaxConnectionsPerUser)
            {
                if (connections.Count == 0)
                {
                    _byUser.Remove(userId);
                }

                return false;
            }

            connections[context.ConnectionId] = new TrackedConnection(context, transport, ++_sequence);
            return true;
        }
    }

    public void Unregister(Guid userId, string connectionId)
    {
        lock (_gate)
        {
            if (_byUser.TryGetValue(userId, out var connections) && connections.Remove(connectionId) && connections.Count == 0)
            {
                _byUser.Remove(userId);
            }
        }
    }

    public void MarkJoined(Guid userId, string connectionId, Guid campaignId)
    {
        lock (_gate)
        {
            if (_byUser.TryGetValue(userId, out var connections) && connections.TryGetValue(connectionId, out var connection))
            {
                connection.Campaigns.Add(campaignId);
            }
        }
    }

    public void MarkLeft(Guid userId, string connectionId, Guid campaignId)
    {
        lock (_gate)
        {
            if (_byUser.TryGetValue(userId, out var connections) && connections.TryGetValue(connectionId, out var connection))
            {
                connection.Campaigns.Remove(campaignId);
            }
        }
    }

    public RealtimeStatusDto GetStatus(Guid userId)
    {
        lock (_gate)
        {
            if (!_byUser.TryGetValue(userId, out var connections) || connections.Count == 0)
            {
                return new RealtimeStatusDto(0, null);
            }

            return new RealtimeStatusDto(connections.Count, connections.Values.MaxBy(c => c.Sequence)!.Transport);
        }
    }

    public Task RemoveFromCampaignAsync(Guid userId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        lock (_gate)
        {
            if (_byUser.TryGetValue(userId, out var connections))
            {
                foreach (var connection in connections.Values)
                {
                    connection.Campaigns.Remove(campaignId);
                }
            }
        }

        return Task.CompletedTask;
    }

    public IReadOnlyList<(string ConnectionId, Guid UserId)> JoinedTo(Guid campaignId)
    {
        lock (_gate)
        {
            return _byUser
                .SelectMany(u => u.Value.Values.Where(c => c.Campaigns.Contains(campaignId)).Select(c => (c.Context.ConnectionId, u.Key)))
                .ToList();
        }
    }

    public IReadOnlyList<string> ConnectionsOf(Guid userId)
    {
        lock (_gate)
        {
            return _byUser.TryGetValue(userId, out var connections) ? connections.Keys.ToList() : [];
        }
    }

    public Task AbortAllAsync(Guid userId, CancellationToken cancellationToken = default)
    {
        List<HubCallerContext> contexts;
        lock (_gate)
        {
            contexts = _byUser.TryGetValue(userId, out var connections) ? connections.Values.Select(c => c.Context).ToList() : [];
        }

        foreach (var context in contexts)
        {
            try
            {
                context.Abort();
            }
            catch (Exception exception)
            {
                logger.LogWarning(exception, "Could not close the connection {ConnectionId} of the user {UserId}.", context.ConnectionId, userId);
            }
        }

        return Task.CompletedTask;
    }

    private sealed class TrackedConnection(HubCallerContext context, string? transport, long sequence)
    {
        public HubCallerContext Context { get; } = context;

        public string? Transport { get; } = transport;

        public long Sequence { get; } = sequence;

        public HashSet<Guid> Campaigns { get; } = [];
    }
}
