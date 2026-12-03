namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public sealed record InstanceCounts(
    int UsersTotal,
    int UsersActive,
    int Campaigns,
    int Characters,
    int ScheduledSessions,
    int Files,
    long FilesBytes);

public interface IInstanceStatsRepository
{
    Task<InstanceCounts> GetCountsAsync(DateTimeOffset now, CancellationToken cancellationToken = default);
}
