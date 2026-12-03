using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Sessions;

namespace OpenTrpg.Core.Api.Endpoints;

public static class SessionEndpoints
{
    public static IEndpointRouteBuilder MapSessionEndpoints(this IEndpointRouteBuilder app)
    {
        var campaigns = app.MapGroup("/api/v1/campaigns/{campaignId:guid}")
            .WithTags("Sessions")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        campaigns.MapGet("/sessions", async (Guid campaignId, [AsParameters] ListSessionsQuery query, ClaimsPrincipal user, ListSessionsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, query, ct)))
            .WithName("ListSessions")
            .WithSummary("Campaign sessions by date. By default only upcoming ones; includePast=true adds past ones and from sets the lower bound. to is exclusive.")
            .ProducesValidationProblem();

        campaigns.MapPost("/sessions", async (Guid campaignId, CreateSessionRequest request, ClaimsPrincipal user, CreateSessionHandler handler, CancellationToken ct) =>
            {
                var session = await handler.HandleAsync(user.GetUserId(), campaignId, request, ct);
                return TypedResults.Created($"/api/v1/sessions/{session.Id}", session);
            })
            .WithName("CreateSession")
            .WithSummary("Schedules a session (sequential number per campaign) and generates its reminders. Requires at least DM. 409 if two simultaneous creations collide: retry.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status409Conflict);

        campaigns.MapGet("/journal", async (Guid campaignId, [AsParameters] JournalQuery query, ClaimsPrincipal user, GetJournalHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, query, ct)))
            .WithName("GetJournal")
            .WithSummary("Journal: sessions with a summary in chronological order (oldest first), paged. Players do not see cancelled ones.")
            .ProducesValidationProblem();

        var group = app.MapGroup("/api/v1/sessions/{id:guid}")
            .WithTags("Sessions")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("", async (Guid id, ClaimsPrincipal user, GetSessionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("GetSession")
            .WithSummary("Session with the attendance responses; only a DM sees the reminders.");

        group.MapPatch("", async (Guid id, UpdateSessionRequest request, ClaimsPrincipal user, UpdateSessionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("UpdateSession")
            .WithSummary("Partial edit; changing startsAt or status regenerates the pending reminders. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapDelete("", async (Guid id, ClaimsPrincipal user, DeleteSessionHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteSession")
            .WithSummary("Deletes the session with its responses and reminders. Requires at least DM.");

        group.MapPut("/rsvp", async (Guid id, RsvpRequest request, ClaimsPrincipal user, RespondToSessionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("RespondToSession")
            .WithSummary("Answers Yes, No or Maybe to the session (any member). 409 if it is cancelled.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPut("/summary", async (Guid id, SetSessionSummaryRequest request, ClaimsPrincipal user, SetSessionSummaryHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("SetSessionSummary")
            .WithSummary("Writes the session summary (markdown) for the journal; empty deletes it. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapPost("/start", async (Guid id, ClaimsPrincipal user, StartSessionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("StartSession")
            .WithSummary("Marks the session as started (startedAt). The first start recovers the active characters' resources that recharge each session; starting it again changes nothing. 409 if it is cancelled. Requires at least DM.")
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPost("/notify", async (Guid id, NotifySessionRequest request, ClaimsPrincipal user, NotifySessionHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, request, ct);
                return TypedResults.Accepted((string?)null);
            })
            .WithName("NotifySession")
            .WithSummary("Sends an email with free text now to the members who have notifications enabled. Requires at least DM.")
            .ProducesValidationProblem();

        app.MapGet("/api/v1/me/sessions", async ([AsParameters] MySessionsQuery query, ClaimsPrincipal user, ListMySessionsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), query, ct)))
            .WithTags("Sessions")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .WithName("ListMySessions")
            .WithSummary("Upcoming scheduled sessions of all my campaigns. from sets the lower bound and to is exclusive.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        return app;
    }
}
