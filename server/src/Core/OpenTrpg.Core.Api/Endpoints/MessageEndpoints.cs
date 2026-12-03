using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Messages;

namespace OpenTrpg.Core.Api.Endpoints;

public static class MessageEndpoints
{
    public static IEndpointRouteBuilder MapMessageEndpoints(this IEndpointRouteBuilder app)
    {
        var campaigns = app.MapGroup("/api/v1/campaigns/{campaignId:guid}/messages")
            .WithTags("Messages")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        campaigns.MapPost("", async (Guid campaignId, SendMessageRequest request, ClaimsPrincipal user, SendMessageHandler handler, CancellationToken ct) =>
                TypedResults.Created($"/api/v1/campaigns/{campaignId}/messages", await handler.HandleAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("SendMessage")
            .WithSummary("Sends a secret message (markdown) to the player of each given character: one message per character. Requires at least DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        campaigns.MapGet("", async (Guid campaignId, [AsParameters] ListMessagesQuery query, ClaimsPrincipal user, ListMessagesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, query, ct)))
            .WithName("ListMessages")
            .WithSummary("Secret messages, most recent first: the DM sees those they sent; the player, those they received.")
            .ProducesValidationProblem();

        campaigns.MapGet("/unread-count", async (Guid campaignId, ClaimsPrincipal user, GetUnreadCountHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, ct)))
            .WithName("GetUnreadMessageCount")
            .WithSummary("Number of unread secret messages of the user in the campaign (0 for DMs).");

        app.MapPost("/api/v1/messages/{id:guid}/read", async (Guid id, ClaimsPrincipal user, MarkMessageReadHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithTags("Messages")
            .RequireAuthorization()
            .WithName("MarkMessageRead")
            .WithSummary("Marks a message as read. Recipient only.")
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        return app;
    }
}
