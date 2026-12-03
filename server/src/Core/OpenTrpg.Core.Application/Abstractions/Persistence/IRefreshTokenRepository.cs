using OpenTrpg.Core.Domain.Users;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public interface IRefreshTokenRepository
{
    Task<RefreshToken?> GetByHashAsync(string tokenHash, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RefreshToken>> ListNotRevokedByUserAsync(Guid userId, CancellationToken cancellationToken = default);

    void Add(RefreshToken token);
}
