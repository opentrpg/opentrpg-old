using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Lore;

namespace OpenTrpg.Core.Api.Endpoints;

public static class LoreEndpoints
{
    public static IEndpointRouteBuilder MapLoreEndpoints(this IEndpointRouteBuilder app)
    {
        var campaigns = app.MapGroup("/api/v1/campaigns/{campaignId:guid}/lore")
            .WithTags("Lore")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        campaigns.MapGet("", async (Guid campaignId, [AsParameters] ListLoreQuery query, ClaimsPrincipal user, ListLoreHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, query, ct)))
            .WithName("ListLore")
            .WithSummary("Lore entries of the campaign as a flat list (parentId builds the tree). Players only see those with Players visibility.")
            .ProducesValidationProblem();

        campaigns.MapPost("", async (Guid campaignId, CreateLoreRequest request, ClaimsPrincipal user, CreateLoreHandler handler, CancellationToken ct) =>
            {
                var entry = await handler.HandleAsync(user.GetUserId(), campaignId, request, ct);
                return TypedResults.Created($"/api/v1/lore/{entry.Id}", entry);
            })
            .WithName("CreateLoreEntry")
            .WithSummary("Creates an entry; the slug is derived from the title (with a numeric suffix if it already exists). Requires at least DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        var group = app.MapGroup("/api/v1/lore/{id:guid}")
            .WithTags("Lore")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("", async (Guid id, ClaimsPrincipal user, GetLoreHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("GetLoreEntry")
            .WithSummary("Entry with its attachments. 404 for players if it is DmOnly.");

        group.MapPatch("", async (Guid id, UpdateLoreRequest request, ClaimsPrincipal user, UpdateLoreHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("UpdateLoreEntry")
            .WithSummary("Partial edit (parentId: null moves it to the root). The slug does not change. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapDelete("", async (Guid id, ClaimsPrincipal user, DeleteLoreHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteLoreEntry")
            .WithSummary("Deletes the entry and its attachments; its children move to the root. Requires at least DM.");

        group.MapPost("/attachments", async (Guid id, AddLoreAttachmentRequest request, ClaimsPrincipal user, AddLoreAttachmentHandler handler, CancellationToken ct) =>
                TypedResults.Created((string?)null, await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("AddLoreAttachment")
            .WithSummary("Attaches a LoreAttachment file of the campaign. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapDelete("/attachments/{attachmentId:guid}", async (Guid id, Guid attachmentId, ClaimsPrincipal user, DeleteLoreAttachmentHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, attachmentId, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteLoreAttachment")
            .WithSummary("Quita un adjunto. Requiere al menos DM.");

        return app;
    }
}
