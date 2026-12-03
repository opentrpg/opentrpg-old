using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Core.Api.Endpoints;

public static class RestRequestEndpoints
{
    public static IEndpointRouteBuilder MapRestRequestEndpoints(this IEndpointRouteBuilder app)
    {
        var characters = app.MapGroup("/api/v1/characters/{id:guid}/rest-requests")
            .WithTags("RestRequests")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        characters.MapPost("", async (Guid id, CreateRestRequestRequest request, ClaimsPrincipal user, CreateRestRequestHandler handler, CancellationToken ct) =>
            {
                var created = await handler.HandleAsync(user.GetUserId(), id, request, ct);
                return TypedResults.Created($"/api/v1/rest-requests/{created.Id}", created);
            })
            .WithName("CreateRestRequest")
            .WithSummary("The owner asks the DM for a rest ({ kind: short|long, hitDice?: { class: n } }). 409 if one is already pending or the character is not active.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        characters.MapDelete("", async (Guid id, ClaimsPrincipal user, CancelRestRequestHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("CancelRestRequest")
            .WithSummary("The owner cancels their character's pending rest (404 if there is none).");

        app.MapGet("/api/v1/campaigns/{campaignId:guid}/rest-requests", async (
                Guid campaignId, string? status, ClaimsPrincipal user, ListRestRequestsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, status, ct)))
            .WithTags("RestRequests")
            .RequireAuthorization()
            .WithName("ListRestRequests")
            .WithSummary("Rest requests of the campaign (DM: all; player: those of their characters). Optional filter ?status=Pending.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        var group = app.MapGroup("/api/v1/rest-requests/{id:guid}")
            .WithTags("RestRequests")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("", async (Guid id, ClaimsPrincipal user, GetRestRequestHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("GetRestRequest")
            .WithSummary("Rest request detail: DMs and the character's owner.");

        group.MapPost("/approve", async (Guid id, ResolveRestRequestRequest? request, ClaimsPrincipal user, ApproveRestRequestHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("ApproveRestRequest")
            .WithSummary("A DM approves the rest and it is applied with the PHB rules (a short rest spends the requested dice that remain). 409 if it is no longer pending.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPost("/reject", async (Guid id, ResolveRestRequestRequest? request, ClaimsPrincipal user, RejectRestRequestHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("RejectRestRequest")
            .WithSummary("A DM rejects the rest (optional { comment? }). 409 if it is no longer pending.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        return app;
    }
}
