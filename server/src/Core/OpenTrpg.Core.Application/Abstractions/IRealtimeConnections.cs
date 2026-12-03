namespace OpenTrpg.Core.Application.Abstractions;

public interface IRealtimeConnections
{
    Task RemoveFromCampaignAsync(Guid userId, Guid campaignId, CancellationToken cancellationToken = default);

    Task AbortAllAsync(Guid userId, CancellationToken cancellationToken = default);
}

public sealed class NoopRealtimeConnections : IRealtimeConnections
{
    public Task RemoveFromCampaignAsync(Guid userId, Guid campaignId, CancellationToken cancellationToken = default) => Task.CompletedTask;

    public Task AbortAllAsync(Guid userId, CancellationToken cancellationToken = default) => Task.CompletedTask;
}
