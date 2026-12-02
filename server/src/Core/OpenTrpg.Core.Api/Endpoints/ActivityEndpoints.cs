using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Activity;

namespace OpenTrpg.Core.Api.Endpoints;

/// <summary>What the players do at the table (rolls, abilities), live for the DMs.</summary>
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
            .WithSummary("Registra una tirada (kind roll) o el uso de una habilidad (kind ability) de un personaje propio (DMs: de cualquiera). Los DMs reciben activity.logged.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        group.MapGet("", async (Guid campaignId, ClaimsPrincipal user, ListActivityHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, ct)))
            .WithName("ListActivity")
            .WithSummary("Las últimas 200 tiradas y habilidades de la campaña, las más recientes primero (en memoria: se vacía al reiniciar el servidor). Requiere al menos DM.")
            .ProducesProblem(StatusCodes.Status403Forbidden);

        return app;
    }
}
