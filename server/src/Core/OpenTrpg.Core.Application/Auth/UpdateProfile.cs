using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Users;
using OpenTrpg.Core.Domain.Users;
using FluentValidation;

namespace OpenTrpg.Core.Application.Auth;

public sealed record UpdateProfileRequest(string? DisplayName, bool? NotificationsEnabled);

public sealed class UpdateProfileRequestValidator : AbstractValidator<UpdateProfileRequest>
{
    public UpdateProfileRequestValidator()
    {
        RuleFor(x => x.DisplayName)
            .NotEmpty().WithMessage(_ => Strings.NameCannotBeEmpty)
            .MaximumLength(User.DisplayNameMaxLength)
            .WithMessage(_ => string.Format(Strings.NameTooLong, User.DisplayNameMaxLength))
            .When(x => x.DisplayName is not null);
    }
}

public sealed class UpdateProfileHandler(IUserRepository users, IUnitOfWork unitOfWork, IRequestLanguage language)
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

        user.SetPreferredLanguage(language.Current);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        return UserDto.From(user);
    }
}
