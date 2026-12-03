using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Sessions;

public sealed partial class GameSession : EntityBase
{
    public const int TitleMaxLength = 200;
    public const int LocationMaxLength = 200;
    public const int NotesMaxLength = 10_000;
    public const int SummaryMaxLength = 100_000;
    public const int MaxDurationMinutes = 24 * 60;

    public const int AssumedDurationMinutes = 240;

    private readonly List<SessionRsvp> _rsvps = [];
    private readonly List<Reminder> _reminders = [];

    private GameSession()
    {
    }

    public Guid CampaignId { get; private set; }

    public int Number { get; private set; }

    public string Title { get; private set; } = string.Empty;

    public DateTimeOffset StartsAt { get; private set; }

    public int? DurationMinutes { get; private set; }

    public string? Location { get; private set; }

    public string? Notes { get; private set; }

    public string? SummaryMarkdown { get; private set; }

    public DateTimeOffset? SummaryUpdatedAt { get; private set; }

    public SessionStatus Status { get; private set; }

    public Guid CreatedByUserId { get; private set; }

    public DateTimeOffset UpdatedAt { get; private set; }

    public DateTimeOffset? StartedAt { get; private set; }

    public IReadOnlyCollection<SessionRsvp> Rsvps => _rsvps;

    public IReadOnlyCollection<Reminder> Reminders => _reminders;

    public static GameSession Create(
        Guid campaignId,
        int number,
        string title,
        DateTimeOffset startsAt,
        int? durationMinutes,
        string? location,
        string? notes,
        Guid createdByUserId,
        DateTimeOffset now) => new()
        {
            CampaignId = campaignId,
            Number = number,
            Title = NormalizeTitle(title),
            StartsAt = startsAt.ToUniversalTime(),
            DurationMinutes = ValidateDuration(durationMinutes),
            Location = NormalizeOptional(location, LocationMaxLength, Strings.LabelLocation),
            Notes = NormalizeOptional(notes, NotesMaxLength, Strings.LabelNotes),
            Status = SessionStatus.Scheduled,
            CreatedByUserId = createdByUserId,
            CreatedAt = now,
            UpdatedAt = now,
        };

    public SessionRsvp? FindRsvp(Guid userId) => _rsvps.FirstOrDefault(r => r.UserId == userId);

    public void Rename(string title, DateTimeOffset now)
    {
        Title = NormalizeTitle(title);
        UpdatedAt = now;
    }

    public void Reschedule(DateTimeOffset startsAt, DateTimeOffset now)
    {
        StartsAt = startsAt.ToUniversalTime();
        UpdatedAt = now;
    }

    public void SetDuration(int? minutes, DateTimeOffset now)
    {
        DurationMinutes = ValidateDuration(minutes);
        UpdatedAt = now;
    }

    public void SetLocation(string? location, DateTimeOffset now)
    {
        Location = NormalizeOptional(location, LocationMaxLength, Strings.LabelLocation);
        UpdatedAt = now;
    }

    public void SetNotes(string? notes, DateTimeOffset now)
    {
        Notes = NormalizeOptional(notes, NotesMaxLength, Strings.LabelNotes);
        UpdatedAt = now;
    }

    public void SetStatus(SessionStatus status, DateTimeOffset now)
    {
        Status = status;
        UpdatedAt = now;
    }

    public bool Start(DateTimeOffset now)
    {
        if (Status == SessionStatus.Cancelled)
        {
            throw DomainException.Conflict(Strings.SessionCancelled);
        }

        if (StartedAt is not null)
        {
            return false;
        }

        StartedAt = now;
        UpdatedAt = now;
        return true;
    }

    public void SetSummary(string? markdown, DateTimeOffset now)
    {
        if (markdown is { Length: > SummaryMaxLength })
        {
            throw DomainException.RuleViolation(string.Format(Strings.SessionSummaryTooLong, SummaryMaxLength));
        }

        if (string.IsNullOrWhiteSpace(markdown))
        {
            SummaryMarkdown = null;
            SummaryUpdatedAt = null;
        }
        else
        {
            SummaryMarkdown = markdown;
            SummaryUpdatedAt = now;
        }

        UpdatedAt = now;
    }

    public bool IsUpcomingOrInProgress(DateTimeOffset now) =>
        StartsAt + TimeSpan.FromMinutes(DurationMinutes ?? AssumedDurationMinutes) >= now;

    private static string NormalizeTitle(string title)
    {
        var trimmed = (title ?? string.Empty).Trim();
        return trimmed.Length is 0 or > TitleMaxLength
            ? throw DomainException.RuleViolation(string.Format(Strings.TitleLength, TitleMaxLength))
            : trimmed;
    }

    private static int? ValidateDuration(int? minutes) => minutes is null or (>= 1 and <= MaxDurationMinutes)
        ? minutes
        : throw DomainException.RuleViolation(string.Format(Strings.SessionDurationRange, MaxDurationMinutes));

    private static string? NormalizeOptional(string? value, int maxLength, string subject)
    {
        var trimmed = value?.Trim();
        if (string.IsNullOrEmpty(trimmed))
        {
            return null;
        }

        return trimmed.Length > maxLength
            ? throw DomainException.RuleViolation(string.Format(Strings.LabelTextTooLong, subject, maxLength))
            : trimmed;
    }
}
