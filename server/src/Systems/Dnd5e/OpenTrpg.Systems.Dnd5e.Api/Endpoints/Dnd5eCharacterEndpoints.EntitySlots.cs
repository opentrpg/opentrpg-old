using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

public static partial class Dnd5eCharacterEndpoints
{
    private static void MapEntitySlotRoutes(RouteGroupBuilder group)
    {
        group.MapPost("/entities/{entityId:guid}/slots/{slotKey}/install", async (Guid id, Guid entityId, string slotKey, EntityInstallRequest request, ClaimsPrincipal user, EntitySlots handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.InstallAsync(user.GetUserId(), id, entityId, slotKey, request, ct)))
            .WithName("InstallEntityItem")
            .WithSummary("Installs one of the owner's inventory items ({ itemId }) in a vehicle slot: allowed kinds, categories and range, slot count and slot limits; only while the change window is open unless a DM. The item stays in the inventory, unequipped, and cannot be equipped, sold, stashed or removed while installed. Owner or DM.")
            .ProducesValidationProblem();

        group.MapDelete("/entities/{entityId:guid}/slots/{slotKey}/items/{itemId:guid}", async (Guid id, Guid entityId, string slotKey, Guid itemId, ClaimsPrincipal user, EntitySlots handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.UninstallAsync(user.GetUserId(), id, entityId, slotKey, itemId, ct)))
            .WithName("UninstallEntityItem")
            .WithSummary("Takes an installed item out of a vehicle slot; it is free again in the inventory. Only while the change window is open unless a DM. Owner or DM.");

        group.MapPost("/entities/{entityId:guid}/slots/close", async (Guid id, Guid entityId, ClaimsPrincipal user, EntitySlots handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.CloseAsync(user.GetUserId(), id, entityId, ct)))
            .WithName("CloseEntitySlotWindow")
            .WithSummary("Closes the vehicle's equipment change window until the next rest of its kind. Owner or DM.");

        group.MapPut("/entities/{entityId:guid}/toggles/{key}", async (Guid id, Guid entityId, string key, EntityToggleRequest request, ClaimsPrincipal user, EntitySlots handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.ToggleAsync(user.GetUserId(), id, entityId, key, request, ct)))
            .WithName("ToggleCharacterEntity")
            .WithSummary("Switches an upgrade toggle ({ on }): while on, its size and speed replace the vehicle's; one that blocks entering refuses to switch on with someone inside (409). Owner or DM.");

        group.MapPut("/entities/{entityId:guid}/slots/{slotKey}/items/{itemId:guid}/enhancement", async (Guid id, Guid entityId, string slotKey, Guid itemId, EntityEnhancementRequest request, ClaimsPrincipal user, EntitySlots handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.EnhanceAsync(user.GetUserId(), id, entityId, slotKey, itemId, request, ct)))
            .WithName("EnhanceEntityItem")
            .WithSummary("Applies an upgrade with an installed enhancement ({ upgradeIndex }) to one installed item; one item per upgrade, moved from any other. Only while the change window is open unless a DM. Owner or DM.")
            .ProducesValidationProblem();
    }
}
