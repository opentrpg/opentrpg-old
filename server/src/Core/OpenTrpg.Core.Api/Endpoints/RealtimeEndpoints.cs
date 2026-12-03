using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Realtime;

namespace OpenTrpg.Core.Api.Endpoints;

public static class RealtimeEndpoints
{
    public static IEndpointRouteBuilder MapRealtimeEndpoints(this IEndpointRouteBuilder app)
    {
        app.MapGet("/api/v1/realtime/status", (ClaimsPrincipal user, ConnectionTracker tracker) =>
                TypedResults.Ok(tracker.GetStatus(user.GetUserId())))
            .WithTags("Realtime")
            .RequireAuthorization()
            .WithName("GetRealtimeStatus")
            .WithSummary("Open connections of the user to the realtime hub and the transport of the latest one (WebSockets, ServerSentEvents or LongPolling).")
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        return app;
    }
}
