using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Items;

namespace OpenTrpg.Core.Api.Endpoints;

public static class PartyStashEndpoints
{
    public static IEndpointRouteBuilder MapPartyStashEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/campaigns/{campaignId:guid}/stash")
            .WithTags("Party stash")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("", async (Guid campaignId, ClaimsPrincipal user, GetStashHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, ct)))
            .WithName("GetPartyStash")
            .WithSummary("Party stash: shared money and items that belong to nobody yet. Any member.");

        group.MapPost("/items", async (Guid campaignId, AddStashItemRequest request, ClaimsPrincipal user, AddStashItemHandler handler, CancellationToken ct) =>
            {
                var item = await handler.HandleAsync(user.GetUserId(), campaignId, request, ct);
                return TypedResults.Created($"/api/v1/campaigns/{campaignId}/stash/items/{item.Id}", item);
            })
            .WithName("AddPartyStashItem")
            .WithSummary("Adds loot to the stash (campaign catalog item and/or custom). Requires at least DM.")
            .ProducesValidationProblem();

        group.MapPatch("/items/{itemId:guid}", async (Guid campaignId, Guid itemId, UpdateStashItemRequest request, ClaimsPrincipal user, UpdateStashItemHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, itemId, request, ct)))
            .WithName("UpdatePartyStashItem")
            .WithSummary("Changes the quantity or notes of a stash item. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapDelete("/items/{itemId:guid}", async (Guid campaignId, Guid itemId, ClaimsPrincipal user, DeleteStashItemHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), campaignId, itemId, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeletePartyStashItem")
            .WithSummary("Removes an item from the stash. Requires at least DM.");

        group.MapPost("/items/{itemId:guid}/take", async (Guid campaignId, Guid itemId, TakeStashItemRequest request, ClaimsPrincipal user, TakeStashItemHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, itemId, request, ct)))
            .WithName("TakePartyStashItem")
            .WithSummary("Moves units from the stash to a character's inventory: the player with one of their own if the campaign allows it; the DM with any. Returns the stash.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPost("/items/return", async (Guid campaignId, ReturnStashItemRequest request, ClaimsPrincipal user, ReturnStashItemHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("ReturnPartyStashItem")
            .WithSummary("Returns units of an inventory item to the stash (same permissions as taking; not entries the game system locks). Returns the stash.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPost("/money", async (Guid campaignId, StashMoneyRequest request, ClaimsPrincipal user, StashMoneyHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("AdjustPartyStashMoney")
            .WithSummary("Adds (positive delta) or withdraws (negative, not below 0) shared money in the system's smallest money unit. Requires at least DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPost("/money/split", async (Guid campaignId, SplitStashMoneyRequest? request, ClaimsPrincipal user, SplitStashMoneyHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, request ?? new SplitStashMoneyRequest(), ct)))
            .WithName("SplitPartyStashMoney")
            .WithSummary("Splits the shared money equally (in the system's smallest money unit) among the active player characters or the given ones; the remainder stays in the stash. Requires at least DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        return app;
    }
}
