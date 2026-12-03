using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Application.Campaigns;

namespace OpenTrpg.Core.Api.Endpoints;

public static class InvitationEndpoints
{
    public static IEndpointRouteBuilder MapInvitationEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1")
            .WithTags("Invitations")
            .RequireAuthorization()
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        group.MapGet("/me/invitations", async (ClaimsPrincipal user, ListMyInvitationsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), ct)))
            .WithName("ListMyInvitations")
            .WithSummary("Pending campaign invitations of the current user.");

        group.MapPost("/invitations/{id:guid}/accept", async (Guid id, ClaimsPrincipal user, AcceptInvitationHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("AcceptInvitation")
            .WithSummary("Accepts the invitation: the user joins the campaign with the invited role.")
            .ProducesProblem(StatusCodes.Status404NotFound)
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPost("/invitations/{id:guid}/decline", async (Guid id, ClaimsPrincipal user, DeclineInvitationHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeclineInvitation")
            .WithSummary("Declines the invitation.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        return app;
    }
}
