using OpenTrpg.Core.Domain.Users;

namespace OpenTrpg.Core.Application.Abstractions;

public sealed record AccessToken(string Token, DateTimeOffset ExpiresAt);

public interface ITokenService
{
    TimeSpan RefreshTokenLifetime { get; }

    AccessToken CreateAccessToken(User user);

    string GenerateOpaqueToken();

    string HashToken(string token);
}
