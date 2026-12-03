using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Users;
using OpenTrpg.Core.Domain.Users;
using FluentValidation;

namespace OpenTrpg.Core.Application.Auth;

public sealed record UpdateProfileRequest(string? DisplayName, bool? NotificationsEnabled, string? Language = null);

public sealed class UpdateProfileRequestValidator : AbstractValidator<UpdateProfileRequest>
{
    public UpdateProfileRequestValidator()
    {
        RuleFor(x => x.DisplayName)
            .NotEmpty().WithMessage(_ => Strings.NameCannotBeEmpty)
            .MaximumLength(User.DisplayNameMaxLength)
            .WithMessage(_ => string.Format(Strings.NameTooLong, User.DisplayNameMaxLength))
            .When(x => x.DisplayName is not null);
        RuleFor(x => x.Language)
            .Must(l => l!.Length == 0 || User.IsValidLanguage(l))
            .WithMessage(_ => Strings.UserLanguageInvalid)
            .When(x => x.Language is not null);
    }
}

public sealed class UpdateProfileHandler(IUserRepository users, IUnitOfWork unitOfWork)
{
    public async Task<UserDto> HandleAsync(Guid currentUserId, UpdateProfileRequest request, CancellationToken cancellationToken = default)
    {
        var user = await users.GetByIdAsync(currentUserId, cancellationToken)
            ?? throw AppException.Unauthorized(Strings.AuthSessionInvalid);

        if (request.DisplayName is not null)
        {
            user.Rename(request.DisplayName);
        }

        if (request.NotificationsEnabled is { } enabled)
        {
            user.SetNotificationsEnabled(enabled);
        }

        if (request.Language is { } preferred)
        {
            user.ChangeLanguage(preferred.Length == 0 ? null : preferred);
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        return UserDto.From(user);
    }
}
