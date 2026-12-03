using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

public static partial class Dnd5eCharacterEndpoints
{
    private static void MapEntityRoutes(RouteGroupBuilder group)
    {
        group.MapPost("/entities", async (Guid id, CreateEntityRequest request, ClaimsPrincipal user, EntitySeating handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.CreateAsync(user.GetUserId(), id, request, ct)))
            .WithName("CreateCharacterEntity")
            .WithSummary("Builds a vehicle the character's features or options grant ({ key, name? }) with full HP. Owner or DM, no approval; 409 if it already exists or is not granted.")
            .ProducesValidationProblem();

        group.MapPost("/entities/{key}/enter", async (Guid id, string key, EnterFormRequest request, ClaimsPrincipal user, EntitySeating handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.EnterFormAsync(user.GetUserId(), id, key, request, ct)))
            .WithName("EnterCharacterForm")
            .WithSummary("Takes a granted form ({ formIndex, name? }; formIndex is required when the grant lists several creatures and defaults to the only one): the form gets the creature's fixed HP and the character its self seat. Returns { character, cost, costLabel }; 409 if already inside.")
            .ProducesValidationProblem();

        group.MapPost("/entities/{entityId:guid}/seats/{seatKey}/enter", async (Guid id, Guid entityId, string seatKey, ClaimsPrincipal user, EntitySeating handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.EnterSeatAsync(user.GetUserId(), id, entityId, seatKey, ct)))
            .WithName("EnterEntitySeat")
            .WithSummary("Seats this character in a free seat of a vehicle of the campaign (size, owner level). Its player or a DM. Returns { character, cost, costLabel }: the cost is a label, nothing is spent.");

        group.MapPost("/entities/exit", async (Guid id, ClaimsPrincipal user, EntitySeating handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.ExitAsync(user.GetUserId(), id, ct)))
            .WithName("ExitEntity")
            .WithSummary("Leaves the vehicle seat or the form this character is in (a form disappears). Returns { character, cost, costLabel }.");

        group.MapPost("/entities/{entityId:guid}/unseat", async (Guid id, Guid entityId, UnseatRequest request, ClaimsPrincipal user, EntitySeating handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.UnseatAsync(user.GetUserId(), id, entityId, request, ct)))
            .WithName("UnseatEntityOccupant")
            .WithSummary("Removes an occupant ({ characterId }) from this character's vehicle. Owner or DM.");

        group.MapPost("/entities/{entityId:guid}/damage", async (Guid id, Guid entityId, EntityDamageRequest request, ClaimsPrincipal user, EntityDamage handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.DamageAsync(user.GetUserId(), id, entityId, request, ct)))
            .WithName("DamageCharacterEntity")
            .WithSummary("Damage ({ amount }) to this character's vehicle or form: temporary HP, then HP (a vehicle stops at 0 and becomes inactive); each occupant of a sharing role takes its share of the incoming amount through its own damage. Owner, occupants' players or DM.")
            .ProducesValidationProblem();

        group.MapPost("/entities/{entityId:guid}/hp", async (Guid id, Guid entityId, EntityHitPointsRequest request, ClaimsPrincipal user, EntityRepairs handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HitPointsAsync(user.GetUserId(), id, entityId, request, ct)))
            .WithName("TrackCharacterEntityHitPoints")
            .WithSummary("Entity HP: { kind: heal, delta, affects? } (409 for excluded creature types), { kind: repair, delta } (owner or DM) or { kind: set, current?, temporary? } (DM).")
            .ProducesValidationProblem();

        group.MapPost("/entities/{entityId:guid}/repair/quick", async (Guid id, Guid entityId, ClaimsPrincipal user, EntityRepairs handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.QuickRepairAsync(user.GetUserId(), id, entityId, ct)))
            .WithName("QuickRepairCharacterEntity")
            .WithSummary("Quick repair of an inactive vehicle: reduced speed until the next damage, HP unchanged. Owner or DM.");

        group.MapPost("/entities/{entityId:guid}/lost", async (Guid id, Guid entityId, ClaimsPrincipal user, EntityRepairs handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.LostAsync(user.GetUserId(), id, entityId, ct)))
            .WithName("LoseCharacterEntity")
            .WithSummary("Marks a vehicle as lost and empties its seats. Owner or DM.");

        group.MapPost("/entities/{entityId:guid}/replace", async (Guid id, Guid entityId, ClaimsPrincipal user, EntityRepairs handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.ReplaceAsync(user.GetUserId(), id, entityId, ct)))
            .WithName("ReplaceCharacterEntity")
            .WithSummary("Replaces a lost vehicle with full HP, paying its replacement cost from the owner's money (recorded as a purchase). Owner or DM.");

        group.MapPut("/entities/attack-ability", async (Guid id, EntityAttackAbilityRequest request, ClaimsPrincipal user, EntityControlHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.AttackAbilityAsync(user.GetUserId(), id, request, ct)))
            .WithName("ChooseEntityAttackAbility")
            .WithSummary("The pilot ({ ability }) picks which of its abilities the vehicle's attacks use, for attack and damage, from the pack's list. Kept until the pilot leaves the seat. Its player or a DM.")
            .ProducesValidationProblem();

        group.MapPut("/entities/{entityId:guid}/order", async (Guid id, Guid entityId, EntityOrderRequest request, ClaimsPrincipal user, EntityControlHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.OrderAsync(user.GetUserId(), id, entityId, request, ct)))
            .WithName("OrderCharacterEntity")
            .WithSummary("Order for the vehicle while nobody pilots it ({ order: wait|follow, distance? }, limited by the pack). Stored and shown as text; nothing moves it. Owner or DM.")
            .ProducesValidationProblem();

        MapEntitySlotRoutes(group);
    }
}
