namespace OpenTrpg.Core.Domain.Sessions;

public sealed class Reminder
{
    public const int MaxAttempts = 3;

    public static readonly TimeSpan RetryDelay = TimeSpan.FromMinutes(5);

    public const int LastErrorMaxLength = 500;

    private Reminder()
    {
    }

    public Guid Id { get; init; } = Guid.NewGuid();

    public Guid SessionId { get; private set; }

    public int OffsetMinutes { get; private set; }

    public DateTimeOffset SendAt { get; private set; }

    public DateTimeOffset? SentAt { get; private set; }

    public int Attempts { get; private set; }

    public DateTimeOffset? LastAttemptAt { get; private set; }

    public DateTimeOffset? FailedAt { get; private set; }

    public string? LastError { get; private set; }

    public bool IsPending => SentAt is null && FailedAt is null;

    internal static Reminder Create(Guid sessionId, int offsetMinutes, DateTimeOffset sendAt) => new()
    {
        SessionId = sessionId,
        OffsetMinutes = offsetMinutes,
        SendAt = sendAt,
    };

    public bool IsDue(DateTimeOffset now) =>
        IsPending && SendAt <= now && (Attempts == 0 || LastAttemptAt is null || LastAttemptAt.Value + RetryDelay <= now);

    public void MarkSent(DateTimeOffset now, string? warning = null)
    {
        SentAt = now;
        LastError = Truncate(warning);
    }

    public void RegisterFailure(DateTimeOffset now, string error)
    {
        Attempts++;
        LastAttemptAt = now;
        LastError = Truncate(error);
        if (Attempts >= MaxAttempts)
        {
            FailedAt = now;
        }
    }

    private static string? Truncate(string? text) =>
        text is { Length: > LastErrorMaxLength } ? text[..LastErrorMaxLength] : text;
}
