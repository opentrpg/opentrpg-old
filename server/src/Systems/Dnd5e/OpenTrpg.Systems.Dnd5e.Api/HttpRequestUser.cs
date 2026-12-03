using System.Security.Claims;
using OpenTrpg.Core.Infrastructure.Auth;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;

namespace OpenTrpg.Systems.Dnd5e.Api;

internal sealed class HttpRequestUser(IHttpContextAccessor accessor) : IRequestUser
{
    public Guid? UserId =>
        accessor.HttpContext?.User is { Identity.IsAuthenticated: true } user
            && Guid.TryParse(user.FindFirstValue(JwtClaimTypes.Subject), out var id)
            ? id
            : null;
}
