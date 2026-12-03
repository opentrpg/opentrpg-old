using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Auth;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Users;
using FluentValidation;
using Microsoft.Extensions.Logging;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Users;

public sealed record CreateUserRequest(string Email, string DisplayName, string Role, string? Language = null);

public sealed class CreateUserRequestValidator : AbstractValidator<CreateUserRequest>
{
    public CreateUserRequestValidator()
    {
        RuleFor(x => x.Email)
            .NotEmpty().WithMessage(_ => Strings.UserEmailRequired)
            .MaximumLength(User.EmailMaxLength).WithMessage(_ => Strings.UserEmailTooLong)
            .EmailAddress().WithMessage(_ => Strings.UserEmailInvalid);
        RuleFor(x => x.DisplayName)
            .NotEmpty().WithMessage(_ => Strings.UserNameRequired)
            .MaximumLength(User.DisplayNameMaxLength)
            .WithMessage(_ => string.Format(Strings.UserNameTooLong, User.DisplayNameMaxLength));
        RuleFor(x => x.Role).Must(UserRoles.IsValid).WithMessage(_ => Strings.UserRoleInvalid);
        RuleFor(x => x.Language)
            .Must(l => User.IsValidLanguage(l!)).WithMessage(_ => Strings.UserLanguageInvalid)
            .When(x => x.Language is not null);
    }
}

public sealed class CreateUserHandler(
    IUserRepository users,
    PasswordTokenIssuer passwordTokens,
    IAccountEmailService emails,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock,
    IRequestLanguage language,
    ILogger<CreateUserHandler> logger)
{
    public async Task<UserDto> HandleAsync(CreateUserRequest request, CancellationToken cancellationToken = default)
    {
        var email = User.NormalizeEmail(request.Email);
        if (await users.EmailExistsAsync(email, cancellationToken))
        {
            throw AppException.Conflict(Strings.UserEmailExists);
        }

        UserRoles.TryParse(request.Role, out var role);
        var user = User.Create(email, request.DisplayName, role, clock.UtcNow);
        user.AdoptLanguage(request.Language ?? language.Current);
        users.Add(user);

        var token = await passwordTokens.IssueAsync(user, PasswordTokenPurpose.Setup, cancellationToken);
        await unitOfWork.SaveChangesAsync(cancellationToken);

        try
        {
            await emails.SendSetupEmailAsync(user, token, cancellationToken);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            logger.LogError(ex, "Could not send the setup email to user {UserId}", user.Id);
        }

        return UserDto.From(user);
    }
}
