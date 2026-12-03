using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Users;
using FluentValidation;

namespace OpenTrpg.Core.Application.Auth;

public sealed record SetPasswordRequest(string Token, string Password);

public sealed class SetPasswordRequestValidator : AbstractValidator<SetPasswordRequest>
{
    public SetPasswordRequestValidator()
    {
        RuleFor(x => x.Token).NotEmpty().WithMessage(_ => Strings.AuthLinkTokenRequired);
        RuleFor(x => x.Password)
            .NotEmpty().WithMessage(_ => Strings.AuthNewPasswordRequired)
            .MinimumLength(PasswordPolicy.MinLength)
            .WithMessage(_ => string.Format(Strings.AuthPasswordTooShort, PasswordPolicy.MinLength))
            .MaximumLength(PasswordPolicy.MaxLength)
            .WithMessage(_ => string.Format(Strings.AuthPasswordTooLong, PasswordPolicy.MaxLength));
    }
}

public sealed class SetPasswordHandler(
    IPasswordTokenRepository passwordTokens,
    IUserRepository users,
    ITokenService tokens,
    IPasswordHasher passwordHasher,
    AuthSessionIssuer sessions,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock,
    IRequestLanguage language)
{
    public async Task HandleAsync(SetPasswordRequest request, CancellationToken cancellationToken = default)
    {
        var now = clock.UtcNow;
        var stored = await passwordTokens.GetByHashAsync(tokens.HashToken(request.Token), cancellationToken);
        if (stored is null || !stored.IsUsable(now))
        {
            throw InvalidToken();
        }

        var user = await users.GetByIdAsync(stored.UserId, cancellationToken) ?? throw InvalidToken();

        user.SetPasswordHash(passwordHasher.Hash(user, request.Password));
        user.SetPreferredLanguage(language.Current);

        foreach (var token in await passwordTokens.ListUnusedByUserAsync(user.Id, purpose: null, cancellationToken))
        {
            token.MarkUsed(now);
        }

        await sessions.RevokeAllAsync(user.Id, cancellationToken);
        await unitOfWork.SaveChangesAsync(cancellationToken);
    }

    private static AppException InvalidToken() =>
        AppException.Validation("token", Strings.AuthLinkInvalid);
}
