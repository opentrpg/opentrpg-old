using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Sessions;

namespace OpenTrpg.Core.Api.Endpoints;

public static class PublicSessionEndpoints
{
    public static IEndpointRouteBuilder MapPublicSessionEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/public/sessions/{id:guid}")
            .WithTags("Public sessions")
            .AllowAnonymous()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("", async (Guid id, string? token, GetPublicSessionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(id, token, ct)))
            .WithName("GetPublicSession")
            .WithSummary("Session as seen by the member the link token was issued to. 401 if the token is not valid.");

        group.MapPost("/rsvp", async (Guid id, string? token, PublicRsvpRequest request, PublicRsvpHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(id, token, request, ct)))
            .WithName("RespondToPublicSession")
            .WithSummary("Answers Yes, No or Maybe on behalf of the token's member. 401 if the token is not valid.")
            .ProducesValidationProblem();

        return app;
    }
}
