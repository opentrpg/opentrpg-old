using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Sessions;
using Microsoft.Extensions.Logging;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Sessions;

public sealed class ReminderProcessor(
    ISessionRepository sessions,
    ICampaignRepository campaigns,
    ISessionEmailService emails,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock,
    ILogger<ReminderProcessor> logger)
{
    public Task<int> ProcessDueAsync(CancellationToken cancellationToken = default) => ProcessDueAsync(clock.UtcNow, cancellationToken);

    public async Task<int> ProcessDueAsync(DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var due = await sessions.ListDueRemindersAsync(now, cancellationToken);
        if (due.Count == 0)
        {
            return 0;
        }

        var members = (await campaigns.ListMemberContactsAsync(due.Select(d => d.CampaignId).Distinct().ToList(), cancellationToken))
            .GroupBy(m => m.CampaignId)
            .ToDictionary(g => g.Key, g => g.ToList());

        foreach (var item in due)
        {
            cancellationToken.ThrowIfCancellationRequested();
            await ProcessOneAsync(item, members.GetValueOrDefault(item.CampaignId) ?? [], now, cancellationToken);
            await unitOfWork.SaveChangesAsync(cancellationToken);
        }

        return due.Count;
    }

    private async Task ProcessOneAsync(DueReminder item, IReadOnlyList<MemberContact> members, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var reminder = item.Reminder;
        var session = item.Session;
        if (session.Status != SessionStatus.Scheduled)
        {
            reminder.MarkSent(now, Strings.SessionReminderSkipped);
            return;
        }

        var context = SessionEmails.ContextOf(session, item.CampaignName, item.TimeZoneId);
        var recipients = members.Where(m => m.WantsEmails).ToList();
        var result = await EmailFanOut.SendAsync(
            recipients,
            m => emails.SendReminderAsync(context, SessionEmails.RecipientOf(m), session.FindRsvp(m.UserId)?.Status, cancellationToken),
            logger,
            cancellationToken);

        if (result.AllFailed)
        {
            var error = result.Failures[0].Message;
            reminder.RegisterFailure(now, error);
            logger.LogWarning(
                "Reminder {ReminderId} of session {SessionId} failed (attempt {Attempts}): {Error}",
                reminder.Id,
                session.Id,
                reminder.Attempts,
                error);
            return;
        }

        reminder.MarkSent(
            now,
            result.Failures.Count > 0 ? string.Format(Strings.SessionReminderSendsFailed, result.Failures.Count, recipients.Count, result.Failures[0].Message) : null);
        logger.LogInformation("Reminder {ReminderId} of session {SessionId} sent to {Count} recipient(s)", reminder.Id, session.Id, result.Delivered);
    }
}
