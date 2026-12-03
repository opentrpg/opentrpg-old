using OpenTrpg.Core.Domain.Sessions;

namespace OpenTrpg.Core.Application.Abstractions;

public sealed record SessionEmailContext(
    Guid SessionId,
    int Number,
    string CampaignName,
    string Title,
    DateTimeOffset StartsAt,
    string TimeZoneId,
    int? DurationMinutes,
    string? Location,
    string? Notes);

public sealed record EmailRecipient(Guid UserId, string Email, string DisplayName, string? Language = null);

public interface ISessionEmailService
{
    Task SendReminderAsync(SessionEmailContext session, EmailRecipient recipient, RsvpStatus? rsvp, CancellationToken cancellationToken = default);

    Task SendNoticeAsync(SessionEmailContext session, EmailRecipient recipient, string subject, string message, CancellationToken cancellationToken = default);
}
