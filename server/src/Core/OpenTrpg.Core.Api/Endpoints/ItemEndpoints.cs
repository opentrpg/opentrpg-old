using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Items;

namespace OpenTrpg.Core.Api.Endpoints;

public static class ItemEndpoints
{
    public static IEndpointRouteBuilder MapItemEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/campaigns/{campaignId:guid}/items")
            .WithTags("Items")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("", async (Guid campaignId, [AsParameters] SearchCampaignItemsQuery query, ClaimsPrincipal user, SearchCampaignItemsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, query, ct)))
            .WithName("SearchCampaignItems")
            .WithSummary("Paged items usable in the campaign (base catalog and homebrew), with search, categories (comma-separated), subcategory (prefix), indexes, the game system's catalog filters (filter=key:value, repeatable, all must match) and source (source=all|catalog|homebrew).")
            .ProducesValidationProblem();

        group.MapGet("/{templateId:guid}", async (Guid campaignId, Guid templateId, ClaimsPrincipal user, GetCampaignItemHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, templateId, ct)))
            .WithName("GetCampaignItem")
            .WithSummary("Detail of a base catalog item or of the campaign's homebrew.");

        group.MapPost("", async (Guid campaignId, ItemTemplateInput input, ClaimsPrincipal user, CreateHomebrewItemHandler handler, CancellationToken ct) =>
            {
                var item = await handler.HandleAsync(user.GetUserId(), campaignId, input, ct);
                return TypedResults.Created($"/api/v1/campaigns/{campaignId}/items/{item.Id}", item);
            })
            .WithName("CreateHomebrewItem")
            .WithSummary("Creates a homebrew item of the campaign. Requires at least DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        group.MapPatch("/{templateId:guid}", async (Guid campaignId, Guid templateId, ItemTemplatePatch patch, ClaimsPrincipal user, UpdateHomebrewItemHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, templateId, patch, ct)))
            .WithName("UpdateHomebrewItem")
            .WithSummary("Edits a homebrew item of the campaign (only the fields sent). Requires at least DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        group.MapDelete("/{templateId:guid}", async (Guid campaignId, Guid templateId, ClaimsPrincipal user, DeleteHomebrewItemHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), campaignId, templateId, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteHomebrewItem")
            .WithSummary("Deletes a homebrew item. 409 if it is in any inventory or shop. Requires at least DM.")
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status409Conflict);

        return app;
    }
}
