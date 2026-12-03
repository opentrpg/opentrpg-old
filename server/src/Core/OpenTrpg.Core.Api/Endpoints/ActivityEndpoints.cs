using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Activity;

namespace OpenTrpg.Core.Api.Endpoints;

public static class ActivityEndpoints
{
    public static IEndpointRouteBuilder MapActivityEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/campaigns/{campaignId:guid}/activity")
            .WithTags("Activity")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPost("", async (Guid campaignId, LogActivityRequest request, ClaimsPrincipal user, LogActivityHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), campaignId, request, ct);
                return TypedResults.NoContent();
            })
            .WithName("LogActivity")
            .WithSummary("Logs a roll (kind roll) or an ability use (kind ability) for the user's own character (DMs: any character). DMs receive activity.logged.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        group.MapGet("", async (Guid campaignId, ClaimsPrincipal user, ListActivityHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, ct)))
            .WithName("ListActivity")
            .WithSummary("The last 200 rolls and abilities of the campaign, most recent first (in memory: cleared when the server restarts). Requires at least DM.")
            .ProducesProblem(StatusCodes.Status403Forbidden);

        return app;
    }
}
