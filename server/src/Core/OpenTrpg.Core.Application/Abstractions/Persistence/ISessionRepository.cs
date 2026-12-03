using OpenTrpg.Core.Domain.Sessions;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public sealed record DueReminder(Reminder Reminder, GameSession Session, Guid CampaignId, string CampaignName, string TimeZoneId);

public interface ISessionRepository
{
    Task<GameSession?> GetWithDetailsAsync(Guid id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<GameSession>> ListByCampaignsAsync(IReadOnlyCollection<Guid> campaignIds, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<GameSession>> ListWithSummaryAsync(Guid campaignId, bool includeCancelled, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<GameSession>> ListUpcomingScheduledAsync(Guid campaignId, DateTimeOffset now, CancellationToken cancellationToken = default);

    Task<int> NextNumberAsync(Guid campaignId, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<DueReminder>> ListDueRemindersAsync(DateTimeOffset now, CancellationToken cancellationToken = default);

    void Add(GameSession session);

    void Remove(GameSession session);

    void AddReminders(IEnumerable<Reminder> reminders);

    void RemoveReminders(IEnumerable<Reminder> reminders);
}
