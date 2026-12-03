using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Domain.Sessions;
using OpenTrpg.Core.Infrastructure.Email.Templates;

namespace OpenTrpg.Core.Infrastructure.Email;

internal sealed class SessionEmailService(IEmailSender sender, ISessionLinkTokens tokens, PublicLinkBuilder links) : ISessionEmailService
{
    private Task<string> BuildSessionLinkAsync(Guid sessionId, Guid userId, CancellationToken cancellationToken) =>
        links.BuildAsync($"/sessions/{sessionId}?token={Uri.EscapeDataString(tokens.Create(sessionId, userId))}", cancellationToken);

    public async Task SendReminderAsync(SessionEmailContext session, EmailRecipient recipient, RsvpStatus? rsvp, CancellationToken cancellationToken = default)
    {
        var link = await BuildSessionLinkAsync(session.SessionId, recipient.UserId, cancellationToken);
        EmailMessage message;
        using (EmailCulture.For(recipient.Language))
        {
            message = SessionEmailTemplates.Reminder(session, recipient, rsvp, link);
        }

        await sender.SendAsync(message, cancellationToken);
    }

    public async Task SendNoticeAsync(SessionEmailContext session, EmailRecipient recipient, string subject, string message, CancellationToken cancellationToken = default)
    {
        var link = await BuildSessionLinkAsync(session.SessionId, recipient.UserId, cancellationToken);
        EmailMessage email;
        using (EmailCulture.For(recipient.Language))
        {
            email = SessionEmailTemplates.Notice(session, recipient, subject, message, link);
        }

        await sender.SendAsync(email, cancellationToken);
    }
}
