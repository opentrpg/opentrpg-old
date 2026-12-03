using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Sessions;
using FluentValidation;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Sessions;

public static class SessionRules
{
    public const int NoticeSubjectMaxLength = 150;
    public const int NoticeMessageMaxLength = 5_000;
    public const int DefaultPageSize = 20;
    public const int MaxPageSize = 100;

    public static string TitleMessage => Strings.SessionTitleInvalid;
    public static string StatusMessage => Strings.SessionStatusInvalid;
    public static string RsvpMessage => Strings.SessionRsvpInvalid;
    public static string TimeZoneMessage => Strings.SessionTimeZoneInvalid;

    public static bool IsValidTitle(string? title) => title?.Trim() is { Length: > 0 and <= GameSession.TitleMaxLength };

    public static bool IsValidDuration(int? minutes) => minutes is null or (>= 1 and <= GameSession.MaxDurationMinutes);
}

public sealed record CreateSessionRequest(string Title, DateTimeOffset StartsAt, int? DurationMinutes = null, string? Location = null, string? Notes = null);

public sealed class CreateSessionRequestValidator : AbstractValidator<CreateSessionRequest>
{
    public CreateSessionRequestValidator()
    {
        RuleFor(x => x.Title).Must(SessionRules.IsValidTitle).WithMessage(_ => SessionRules.TitleMessage);
        RuleFor(x => x.StartsAt).NotEmpty().WithMessage(_ => Strings.SessionStartRequired);
        RuleFor(x => x.DurationMinutes).Must(SessionRules.IsValidDuration)
            .WithMessage(_ => string.Format(Strings.SessionDurationRange, GameSession.MaxDurationMinutes));
        RuleFor(x => x.Location).MaximumLength(GameSession.LocationMaxLength)
            .WithMessage(_ => string.Format(Strings.SessionLocationTooLong, GameSession.LocationMaxLength));
        RuleFor(x => x.Notes).MaximumLength(GameSession.NotesMaxLength)
            .WithMessage(_ => string.Format(Strings.SessionNotesTooLong, GameSession.NotesMaxLength));
    }
}

public sealed record UpdateSessionRequest
{
    public string? Title { get; init; }

    public DateTimeOffset? StartsAt { get; init; }

    public Optional<int?> DurationMinutes { get; init; }

    public Optional<string?> Location { get; init; }

    public Optional<string?> Notes { get; init; }

    public string? Status { get; init; }
}

public sealed class UpdateSessionRequestValidator : AbstractValidator<UpdateSessionRequest>
{
    public UpdateSessionRequestValidator()
    {
        RuleFor(x => x.Title).Must(SessionRules.IsValidTitle).When(x => x.Title is not null).WithMessage(_ => SessionRules.TitleMessage);
        RuleFor(x => x.StartsAt).NotEqual(default(DateTimeOffset)).When(x => x.StartsAt is not null)
            .WithMessage(_ => Strings.SessionStartInvalid);
        RuleFor(x => x.DurationMinutes.Value).Must(SessionRules.IsValidDuration).When(x => x.DurationMinutes.IsSet)
            .OverridePropertyName("DurationMinutes")
            .WithMessage(_ => string.Format(Strings.SessionDurationRange, GameSession.MaxDurationMinutes));
        RuleFor(x => x.Location.Value).MaximumLength(GameSession.LocationMaxLength).When(x => x.Location.IsSet)
            .OverridePropertyName("Location")
            .WithMessage(_ => string.Format(Strings.SessionLocationTooLong, GameSession.LocationMaxLength));
        RuleFor(x => x.Notes.Value).MaximumLength(GameSession.NotesMaxLength).When(x => x.Notes.IsSet)
            .OverridePropertyName("Notes")
            .WithMessage(_ => string.Format(Strings.SessionNotesTooLong, GameSession.NotesMaxLength));
        RuleFor(x => x.Status).Must(EnumNames.IsValid<SessionStatus>).When(x => x.Status is not null)
            .WithMessage(_ => SessionRules.StatusMessage);
    }
}

public sealed record SetSessionSummaryRequest(string? SummaryMarkdown);

public sealed class SetSessionSummaryRequestValidator : AbstractValidator<SetSessionSummaryRequest>
{
    public SetSessionSummaryRequestValidator()
    {
        RuleFor(x => x.SummaryMarkdown).MaximumLength(GameSession.SummaryMaxLength)
            .WithMessage(_ => string.Format(Strings.SessionSummaryTooLong, GameSession.SummaryMaxLength));
    }
}

public sealed record RsvpRequest(string Status, string? Comment = null);

public sealed class RsvpRequestValidator : AbstractValidator<RsvpRequest>
{
    public RsvpRequestValidator()
    {
        RuleFor(x => x.Status).Must(EnumNames.IsValid<RsvpStatus>).WithMessage(_ => SessionRules.RsvpMessage);
        RuleFor(x => x.Comment).MaximumLength(SessionRsvp.CommentMaxLength)
            .WithMessage(_ => string.Format(Strings.SessionRsvpCommentTooLong, SessionRsvp.CommentMaxLength));
    }
}

public sealed record NotifySessionRequest(string Subject, string Message);

public sealed class NotifySessionRequestValidator : AbstractValidator<NotifySessionRequest>
{
    public NotifySessionRequestValidator()
    {
        RuleFor(x => x.Subject).NotEmpty().WithMessage(_ => Strings.SessionNoticeSubjectRequired)
            .MaximumLength(SessionRules.NoticeSubjectMaxLength)
            .WithMessage(_ => string.Format(Strings.SessionNoticeSubjectTooLong, SessionRules.NoticeSubjectMaxLength))
            .Must(s => s is null || !s.Contains('\r') && !s.Contains('\n')).WithMessage(_ => Strings.SessionNoticeSubjectSingleLine);
        RuleFor(x => x.Message).NotEmpty().WithMessage(_ => Strings.SessionNoticeMessageRequired)
            .MaximumLength(SessionRules.NoticeMessageMaxLength)
            .WithMessage(_ => string.Format(Strings.SessionNoticeMessageTooLong, SessionRules.NoticeMessageMaxLength));
    }
}

public sealed record ListSessionsQuery(DateTimeOffset? From, DateTimeOffset? To, bool? IncludePast);

public sealed class ListSessionsQueryValidator : AbstractValidator<ListSessionsQuery>
{
    public ListSessionsQueryValidator()
    {
        RuleFor(x => x.To).GreaterThan(x => x.From!.Value).When(x => x.From is not null && x.To is not null)
            .WithMessage(_ => Strings.SessionRangeOrder);
    }
}

public sealed record MySessionsQuery(DateTimeOffset? From, DateTimeOffset? To);

public sealed class MySessionsQueryValidator : AbstractValidator<MySessionsQuery>
{
    public MySessionsQueryValidator()
    {
        RuleFor(x => x.To).GreaterThan(x => x.From!.Value).When(x => x.From is not null && x.To is not null)
            .WithMessage(_ => Strings.SessionRangeOrder);
    }
}

public sealed record JournalQuery(int? Page, int? PageSize);

public sealed class JournalQueryValidator : AbstractValidator<JournalQuery>
{
    public JournalQueryValidator()
    {
        RuleFor(x => x.Page).GreaterThanOrEqualTo(1).WithMessage(_ => Strings.SessionPageMin);
        RuleFor(x => x.PageSize).InclusiveBetween(1, SessionRules.MaxPageSize)
            .WithMessage(_ => string.Format(Strings.SessionPageSizeRange, SessionRules.MaxPageSize));
    }
}

public sealed record PublicRsvpRequest(string Status);

public sealed class PublicRsvpRequestValidator : AbstractValidator<PublicRsvpRequest>
{
    public PublicRsvpRequestValidator()
    {
        RuleFor(x => x.Status).Must(EnumNames.IsValid<RsvpStatus>).WithMessage(_ => SessionRules.RsvpMessage);
    }
}
