namespace OpenTrpg.Core.Application.Sessions;

public sealed record RsvpDto(Guid UserId, string DisplayName, string Status, string? Comment);

public sealed record RsvpCountsDto(int Yes, int No, int Maybe, int Pending);

public sealed record ReminderDto(int OffsetMinutes, DateTimeOffset SendAt, DateTimeOffset? SentAt, DateTimeOffset? FailedAt);

public sealed record SessionDto(
    Guid Id,
    int Number,
    Guid CampaignId,
    string CampaignName,
    string Title,
    DateTimeOffset StartsAt,
    string StartsAtLocal,
    string TimeZoneId,
    int? DurationMinutes,
    string? Location,
    string? Notes,
    string? SummaryMarkdown,
    DateTimeOffset? SummaryUpdatedAt,
    string Status,
    string? MyRsvp,
    IReadOnlyList<RsvpDto> Rsvps,
    RsvpCountsDto Counts,
    IReadOnlyList<ReminderDto>? Reminders)
{
    public DateTimeOffset? StartedAt { get; init; }
}

public sealed record SessionSummaryDto(
    Guid Id,
    int Number,
    string Title,
    DateTimeOffset StartsAt,
    string StartsAtLocal,
    string Status,
    string SummaryMarkdown,
    DateTimeOffset? SummaryUpdatedAt);

public sealed record PublicSessionDto(
    Guid Id,
    int Number,
    string CampaignName,
    string Title,
    DateTimeOffset StartsAt,
    string StartsAtLocal,
    string TimeZoneId,
    int? DurationMinutes,
    string? Location,
    string? Notes,
    string Status,
    string UserDisplayName,
    string? MyRsvp,
    string? MyComment);
