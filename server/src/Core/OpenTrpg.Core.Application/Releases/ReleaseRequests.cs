using OpenTrpg.Core.Domain.Releases;
using FluentValidation;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Releases;

public sealed record PublishReleaseRequest(string? Version, int? BuildNumber, string? Notes, bool? IsMandatory, Guid? FileId);

public sealed class PublishReleaseRequestValidator : AbstractValidator<PublishReleaseRequest>
{
    public PublishReleaseRequestValidator()
    {
        RuleFor(x => x.Version)
            .Must(version => AppRelease.IsValidVersion(version?.Trim()))
            .WithMessage(_ => Strings.ReleaseVersionFormat);
        RuleFor(x => x.BuildNumber)
            .NotNull().WithMessage(_ => Strings.ReleaseBuildRequired)
            .GreaterThanOrEqualTo(1).WithMessage(_ => Strings.ReleaseBuildInvalid);
        RuleFor(x => x.Notes)
            .MaximumLength(AppRelease.NotesMaxLength)
            .WithMessage(_ => string.Format(Strings.ReleaseNotesTooLong, AppRelease.NotesMaxLength));
    }
}
