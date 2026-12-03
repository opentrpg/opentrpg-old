using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using FluentValidation;

namespace OpenTrpg.Core.Application.Auth;

public sealed record RefreshRequest(string RefreshToken);

public sealed class RefreshRequestValidator : AbstractValidator<RefreshRequest>
{
    public RefreshRequestValidator()
    {
        RuleFor(x => x.RefreshToken).NotEmpty().WithMessage(_ => Strings.AuthRefreshTokenRequired);
    }
}

public sealed class RefreshHandler(
    IRefreshTokenRepository refreshTokens,
    IUserRepository users,
    ITokenService tokens,
    AuthSessionIssuer sessions,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock)
{
    public async Task<AuthResponse> HandleAsync(RefreshRequest request, CancellationToken cancellationToken = default)
    {
        var now = clock.UtcNow;
        var stored = await refreshTokens.GetByHashAsync(tokens.HashToken(request.RefreshToken), cancellationToken)
            ?? throw InvalidSession();

        if (stored.IsRevoked)
        {
            await sessions.RevokeAllAsync(stored.UserId, cancellationToken);
            await unitOfWork.SaveChangesAsync(cancellationToken);
            throw InvalidSession();
        }

        if (stored.IsExpired(now))
        {
            throw InvalidSession();
        }

        var user = await users.GetByIdAsync(stored.UserId, cancellationToken);
        if (user is null || !user.IsActive)
        {
            stored.Revoke(now);
            await unitOfWork.SaveChangesAsync(cancellationToken);
            throw InvalidSession();
        }

        var (response, newTokenHash) = sessions.Issue(user);
        stored.Revoke(now, newTokenHash);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        return response;
    }

    private static AppException InvalidSession() => AppException.Unauthorized(Strings.AuthSessionInvalidOrExpired);
}
