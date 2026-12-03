using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Auth;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Users;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Users;

public sealed class ResendSetupEmailHandler(
    IUserRepository users,
    PasswordTokenIssuer passwordTokens,
    IAccountEmailService emails,
    IUnitOfWork unitOfWork)
{
    public async Task HandleAsync(Guid userId, CancellationToken cancellationToken = default)
    {
        var user = await users.GetByIdAsync(userId, cancellationToken)
            ?? throw AppException.NotFound(Strings.UserNotFound);

        var token = await passwordTokens.IssueAsync(user, PasswordTokenPurpose.Setup, cancellationToken);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await emails.SendSetupEmailAsync(user, token, cancellationToken);
    }
}
