using OpenTrpg.Core.Domain.Users;

namespace OpenTrpg.Core.Application.Abstractions;

public interface IAccountEmailService
{
    Task<string> BuildSetPasswordLinkAsync(string token, CancellationToken cancellationToken = default);

    Task SendSetupEmailAsync(User user, string token, CancellationToken cancellationToken = default);

    Task SendResetEmailAsync(User user, string token, CancellationToken cancellationToken = default);
}
