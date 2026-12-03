using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Items;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.AspNetCore.Mvc;
using OpenTrpg.Core.Application.Common;

namespace OpenTrpg.Core.Api.Endpoints;

public static class InventoryEndpoints
{
    public static IEndpointRouteBuilder MapInventoryEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/characters/{id:guid}")
            .WithTags("Inventory")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/inventory", async (Guid id, ClaimsPrincipal user, GetInventoryHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("GetInventory")
            .WithSummary("Character inventory with money, total weight and the game system's part. Owner and DMs.");

        group.MapPost("/inventory", async Task<Results<Created<CharacterItemDto>, Accepted<ChangeRequestDto>>> (
                Guid id, AddInventoryItemRequest request, ClaimsPrincipal user, AddInventoryItemHandler handler, CancellationToken ct) =>
            {
                var result = await handler.HandleAsync(user.GetUserId(), id, request, ct);
                return result.ChangeRequest is { } changeRequest
                    ? TypedResults.Accepted($"/api/v1/change-requests/{changeRequest.Id}", changeRequest)
                    : TypedResults.Created($"/api/v1/characters/{id}/inventory/{result.Item!.Id}", result.Item);
            })
            .WithName("AddInventoryItem")
            .WithSummary("Adds an item: 201 if applied (DM or owner while draft); 202 with the AddItem/CustomItem request if the character is active.")
            .ProducesValidationProblem();

        group.MapPatch("/inventory/{itemId:guid}", async (Guid id, Guid itemId, UpdateInventoryItemRequest request, ClaimsPrincipal user, UpdateInventoryItemHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, itemId, request, ct)))
            .WithName("UpdateInventoryItem")
            .WithSummary("Equips, annotates, reorders or sets the charges of an item and hands its system part to the game system, without approval (owner or DM).")
            .ProducesValidationProblem();

        group.MapPost("/inventory/{itemId:guid}/use", async (Guid id, Guid itemId, AmountRequest? request, ClaimsPrincipal user, UseInventoryItemHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, itemId, request, ct)))
            .WithName("UseInventoryItem")
            .WithSummary("Uses an item: subtracts charges or quantity (a depleted consumable disappears). Returns the inventory.")
            .ProducesValidationProblem();

        group.MapDelete("/inventory/{itemId:guid}", async Task<Results<NoContent, Accepted<ChangeRequestDto>>> (
                Guid id,
                Guid itemId,
                [FromBody] RemoveInventoryItemRequest? body,
                int? quantity,
                ClaimsPrincipal user,
                RemoveInventoryItemHandler handler,
                CancellationToken ct) =>
            {
                var request = body ?? (quantity is null ? null : new RemoveInventoryItemRequest(quantity));
                var changeRequest = await handler.HandleAsync(user.GetUserId(), id, itemId, request, ct);
                return changeRequest is null
                    ? TypedResults.NoContent()
                    : TypedResults.Accepted($"/api/v1/change-requests/{changeRequest.Id}", changeRequest);
            })
            .WithName("RemoveInventoryItem")
            .WithSummary("Removes units of an item (all if quantity is not given): 204 if applied (DM or draft); 202 with the RemoveItem request if the character is active.")
            .ProducesValidationProblem();

        group.MapPost("/money", async Task<Results<Ok<InventoryDto>, Accepted<ChangeRequestDto>>> (
                Guid id, AdjustMoneyRequest request, ClaimsPrincipal user, AdjustMoneyHandler handler, CancellationToken ct) =>
            {
                var result = await handler.HandleAsync(user.GetUserId(), id, request, ct);
                return result.ChangeRequest is { } changeRequest
                    ? TypedResults.Accepted($"/api/v1/change-requests/{changeRequest.Id}", changeRequest)
                    : TypedResults.Ok(result.Inventory!);
            })
            .WithName("AdjustMoney")
            .WithSummary("Adjusts the money (delta in the system's smallest money unit): 200 with the inventory if applied (DM or draft); 202 with the AdjustMoney request if the character is active.")
            .ProducesValidationProblem();

        return app;
    }
}
