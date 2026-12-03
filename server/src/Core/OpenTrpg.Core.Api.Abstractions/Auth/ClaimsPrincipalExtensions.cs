using System.Security.Claims;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Infrastructure.Auth;
using OpenTrpg.Core.Api.Abstractions.Resources;

namespace OpenTrpg.Core.Api.Auth;

public static class ClaimsPrincipalExtensions
{
    public static Guid GetUserId(this ClaimsPrincipal principal) =>
        Guid.TryParse(principal.FindFirstValue(JwtClaimTypes.Subject), out var id)
            ? id
            : throw AppException.Unauthorized(Strings.SessionInvalid);
}
