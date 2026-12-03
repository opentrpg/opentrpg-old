using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Users;
using FluentValidation;

namespace OpenTrpg.Core.Application.Auth;

public sealed record LoginRequest(string Email, string Password);

public sealed class LoginRequestValidator : AbstractValidator<LoginRequest>
{
    public LoginRequestValidator()
    {
        RuleFor(x => x.Email).NotEmpty().WithMessage(_ => Strings.AuthEmailRequired);
        RuleFor(x => x.Password).NotEmpty().WithMessage(_ => Strings.AuthPasswordRequired);
    }
}

public sealed class LoginHandler(
    IUserRepository users,
    IPasswordHasher passwordHasher,
    AuthSessionIssuer sessions,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock,
    IRequestLanguage language)
{
    public async Task<AuthResponse> HandleAsync(LoginRequest request, CancellationToken cancellationToken = default)
    {
        var user = await users.GetByEmailAsync(User.NormalizeEmail(request.Email), cancellationToken);
        if (user is null || !user.IsActive || user.PasswordHash is null)
        {
            throw InvalidCredentials();
        }

        var outcome = passwordHasher.Verify(user, user.PasswordHash, request.Password);
        if (outcome == PasswordVerificationOutcome.Failed)
        {
            throw InvalidCredentials();
        }

        if (outcome == PasswordVerificationOutcome.SuccessRehashNeeded)
        {
            user.SetPasswordHash(passwordHasher.Hash(user, request.Password));
        }

        user.RecordLogin(clock.UtcNow);
        user.SetPreferredLanguage(language.Current);
        var (response, _) = sessions.Issue(user);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        return response;
    }

    private static AppException InvalidCredentials() => AppException.Unauthorized(Strings.AuthCredentialsInvalid);
}
