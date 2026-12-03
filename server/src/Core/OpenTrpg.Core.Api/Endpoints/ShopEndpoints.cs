using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Items;

namespace OpenTrpg.Core.Api.Endpoints;

public static class ShopEndpoints
{
    public static IEndpointRouteBuilder MapShopEndpoints(this IEndpointRouteBuilder app)
    {
        var campaigns = app.MapGroup("/api/v1/campaigns/{campaignId:guid}")
            .WithTags("Shops")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        campaigns.MapGet("/shops", async (Guid campaignId, ClaimsPrincipal user, ListShopsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, ct)))
            .WithName("ListShops")
            .WithSummary("Shops of the campaign. Players only see the open ones.");

        campaigns.MapPost("/shops", async (Guid campaignId, CreateShopRequest request, ClaimsPrincipal user, CreateShopHandler handler, CancellationToken ct) =>
            {
                var shop = await handler.HandleAsync(user.GetUserId(), campaignId, request, ct);
                return TypedResults.Created($"/api/v1/shops/{shop.Id}", shop);
            })
            .WithName("CreateShop")
            .WithSummary("Crea una tienda (cerrada). Requiere al menos DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        campaigns.MapGet("/transactions", async (Guid campaignId, [AsParameters] ListTransactionsQuery query, ClaimsPrincipal user, ListTransactionsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, query, ct)))
            .WithName("ListTransactions")
            .WithSummary("Purchases and sales of the campaign, most recent first (DM: all; player: those of their characters).")
            .ProducesValidationProblem();

        var group = app.MapGroup("/api/v1/shops/{id:guid}")
            .WithTags("Shops")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("", async (Guid id, ClaimsPrincipal user, GetShopHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("GetShop")
            .WithSummary("Shop with its effective items, prices and stock. 404 for players if it is closed.");

        group.MapPatch("", async (Guid id, UpdateShopRequest request, ClaimsPrincipal user, UpdateShopHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("UpdateShop")
            .WithSummary("Changes name, description, open state or buyback percentage. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapDelete("", async (Guid id, ClaimsPrincipal user, DeleteShopHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteShop")
            .WithSummary("Deletes the shop with its items and its transaction history. Requires at least DM.");

        group.MapPost("/items", async (Guid id, AddShopItemRequest request, ClaimsPrincipal user, AddShopItemHandler handler, CancellationToken ct) =>
                TypedResults.Created((string?)null, await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("AddShopItem")
            .WithSummary("Adds an item to the shop (template and/or overrides, price in the system's smallest money unit, optional stock). Requires at least DM.")
            .ProducesValidationProblem();

        group.MapPost("/items/bulk", async (Guid id, AddShopItemsBulkRequest request, ClaimsPrincipal user, AddShopItemsBulkHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("AddShopItemsBulk")
            .WithSummary("Adds several catalog items at once (all or nothing); without a price it uses the list price. Returns the shop. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapPatch("/items/{shopItemId:guid}", async (Guid id, Guid shopItemId, UpdateShopItemRequest request, ClaimsPrincipal user, UpdateShopItemHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, shopItemId, request, ct)))
            .WithName("UpdateShopItem")
            .WithSummary("Changes price, stock (null = unlimited), overrides or order of a shop item. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapDelete("/items/{shopItemId:guid}", async (Guid id, Guid shopItemId, ClaimsPrincipal user, DeleteShopItemHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, shopItemId, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteShopItem")
            .WithSummary("Removes an item from the shop. Requires at least DM.");

        group.MapPost("/buy", async (Guid id, BuyRequest request, ClaimsPrincipal user, BuyHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("BuyFromShop")
            .WithSummary("Atomic purchase: 400 without money or stock, 403 someone else's character, 409 shop closed or concurrent purchase.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPost("/sell", async (Guid id, SellRequest request, ClaimsPrincipal user, SellHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("SellToShop")
            .WithSummary("Atomic sale at the shop's buyback percentage: 400 if the game system locks the entry or not enough quantity, 409 shop closed.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        return app;
    }
}
