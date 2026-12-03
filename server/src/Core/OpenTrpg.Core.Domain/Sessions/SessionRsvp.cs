using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Sessions;

public sealed class SessionRsvp
{
    public const int CommentMaxLength = 500;

    private SessionRsvp()
    {
    }

    public Guid Id { get; init; } = Guid.NewGuid();

    public Guid SessionId { get; private set; }

    public Guid UserId { get; private set; }

    public RsvpStatus Status { get; private set; }

    public string? Comment { get; private set; }

    public DateTimeOffset UpdatedAt { get; private set; }

    internal static SessionRsvp Create(Guid sessionId, Guid userId, RsvpStatus status, string? comment, DateTimeOffset now)
    {
        var rsvp = new SessionRsvp { SessionId = sessionId, UserId = userId };
        rsvp.Update(status, comment, now);
        return rsvp;
    }

    internal void Update(RsvpStatus status, string? comment, DateTimeOffset now)
    {
        var trimmed = comment?.Trim();
        if (trimmed is { Length: > CommentMaxLength })
        {
            throw DomainException.RuleViolation(string.Format(Strings.CommentTooLong, CommentMaxLength));
        }

        Status = status;
        Comment = string.IsNullOrEmpty(trimmed) ? null : trimmed;
        UpdatedAt = now;
    }
}
