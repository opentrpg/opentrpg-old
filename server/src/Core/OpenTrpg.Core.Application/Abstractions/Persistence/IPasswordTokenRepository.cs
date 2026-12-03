using OpenTrpg.Core.Domain.Users;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public interface IPasswordTokenRepository
{
    Task<PasswordToken?> GetByHashAsync(string tokenHash, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<PasswordToken>> ListUnusedByUserAsync(Guid userId, PasswordTokenPurpose? purpose, CancellationToken cancellationToken = default);

    void Add(PasswordToken token);
}
