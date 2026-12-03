using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using FluentValidation;

namespace OpenTrpg.Core.Application.Auth;

public sealed record LogoutRequest(string RefreshToken);

public sealed class LogoutRequestValidator : AbstractValidator<LogoutRequest>
{
    public LogoutRequestValidator()
    {
        RuleFor(x => x.RefreshToken).NotEmpty().WithMessage(_ => Strings.AuthRefreshTokenRequired);
    }
}

public sealed class LogoutHandler(
    IRefreshTokenRepository refreshTokens,
    ITokenService tokens,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock)
{
    public async Task HandleAsync(Guid currentUserId, LogoutRequest request, CancellationToken cancellationToken = default)
    {
        var stored = await refreshTokens.GetByHashAsync(tokens.HashToken(request.RefreshToken), cancellationToken);
        if (stored is null || stored.UserId != currentUserId || stored.IsRevoked)
        {
            return;
        }

        stored.Revoke(clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);
    }
}
