using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using Microsoft.AspNetCore.Http.HttpResults;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

public static partial class Dnd5eCharacterEndpoints
{
    private static void MapSpellAndResourceRoutes(RouteGroupBuilder group)
    {
        group.MapPost("/concentration", async (Guid id, ConcentrationRequest request, ClaimsPrincipal user, SetConcentrationHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("SetCharacterConcentration")
            .WithSummary("Starts concentrating on a spell, or stops with spellIndex null.")
            .ProducesValidationProblem();

        group.MapPost("/spell-slots/{level:int}/spend", async (Guid id, int level, AmountRequest? request, ClaimsPrincipal user, SpellSlotHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.SpendAsync(user.GetUserId(), id, level, request, ct)))
            .WithName("SpendSpellSlot")
            .WithSummary("Spends spell slots of a level (0 = pact). 400 if none remain.")
            .ProducesValidationProblem();

        group.MapPost("/spell-slots/{level:int}/restore", async (Guid id, int level, AmountRequest? request, ClaimsPrincipal user, SpellSlotHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.RestoreAsync(user.GetUserId(), id, level, request, ct)))
            .WithName("RestoreSpellSlot")
            .WithSummary("Recovers spent spell slots of a level (0 = pact).")
            .ProducesValidationProblem();

        group.MapPost("/spells/{spellIndex}/cast", async (Guid id, string spellIndex, CastSpellRequest? request, ClaimsPrincipal user, CastSpellHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, spellIndex, request, ct)))
            .WithName("CastCharacterSpell")
            .WithSummary("Casts a spell of the character ({ classIndex?, level?, ritual? }) and decides the cost: ritual or cantrip, nothing; granted spell with long-rest uses, one use of its resource; class that casts with HP, one use and its HP; otherwise, a slot of the requested level or a pact slot of that level (without a level: the spell's level, or the pact slot level for a pact caster). A class that prepares spells casts only prepared leveled spells; unprepared rituals only from a spellbook. Returns { character, cost, slotLevel, usesLeft, hitPointsLost }; 400 if there is nothing to pay it with.")
            .ProducesValidationProblem();

        group.MapPost("/resources", async (Guid id, AddResourceRequest request, ClaimsPrincipal user, ResourceHandler handler, CancellationToken ct) =>
                TypedResults.Created((string?)null, await handler.AddAsync(user.GetUserId(), id, request, ct)))
            .WithName("AddCharacterResource")
            .WithSummary("Adds a manual resource (owner or DM).")
            .ProducesValidationProblem();

        group.MapPost("/resources/{resourceId:guid}/spend", async (Guid id, Guid resourceId, AmountRequest? request, ClaimsPrincipal user, ResourceHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.SpendAsync(user.GetUserId(), id, resourceId, request, ct)))
            .WithName("SpendCharacterResource")
            .WithSummary("Spends uses of a resource. 400 if none remain.")
            .ProducesValidationProblem();

        group.MapPost("/resources/{resourceId:guid}/restore", async (Guid id, Guid resourceId, AmountRequest? request, ClaimsPrincipal user, ResourceHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.RestoreAsync(user.GetUserId(), id, resourceId, request, ct)))
            .WithName("RestoreCharacterResource")
            .WithSummary("Recovers spent uses of a resource.")
            .ProducesValidationProblem();

        group.MapPost("/resources/initiative", async (Guid id, ClaimsPrincipal user, ResourceHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.RechargeOnInitiativeAsync(user.GetUserId(), id, ct)))
            .WithName("RechargeResourcesOnInitiative")
            .WithSummary("Recovers the resources that return when rolling initiative (owner or DM, without approval).");

        group.MapPost("/resources/{resourceId:guid}/recharge-roll", async (Guid id, Guid resourceId, RechargeRollRequest request, ClaimsPrincipal user, ResourceHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.RollRechargeAsync(user.GetUserId(), id, resourceId, request, ct)))
            .WithName("RollResourceRecharge")
            .WithSummary("Records the recharge roll of a resource: with the minimum or more it recovers all its uses.");

        group.MapPost("/resources/{resourceId:guid}/rolls", async (Guid id, Guid resourceId, ResourceRollsRequest request, ClaimsPrincipal user, ResourceHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.RecordRollsAsync(user.GetUserId(), id, resourceId, request, ct)))
            .WithName("RecordResourceRolls")
            .WithSummary("Saves the rolls of a resource that rolls on rest ({ values: [14, 3] }: as many as it asks for, each 1..die) and clears the pending one. Owner or DM, without approval.")
            .ProducesValidationProblem();

        group.MapDelete("/resources/{resourceId:guid}", async (Guid id, Guid resourceId, ClaimsPrincipal user, ResourceHandler handler, CancellationToken ct) =>
            {
                await handler.DeleteAsync(user.GetUserId(), id, resourceId, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteCharacterResource")
            .WithSummary("Deletes a manual resource (automatic class resources cannot be deleted).")
            .ProducesProblem(StatusCodes.Status400BadRequest);

        group.MapPost("/rest/short", async (Guid id, ShortRestRequest? request, ClaimsPrincipal user, RestHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.ShortRestAsync(user.GetUserId(), id, request, ct)))
            .WithName("ShortRest")
            .WithSummary("Short rest applied by a DM: spends hit dice ({ hitDice: { class: n }, entityHitDice?: { entityId, dice: { class: n } } }: the second set repairs the owner's vehicle), restores short rest resources and pact slots. Players: 403 (they request the rest with rest-requests).")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        group.MapPost("/rest/long", async (Guid id, ClaimsPrincipal user, RestHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.LongRestAsync(user.GetUserId(), id, ct)))
            .WithName("LongRest")
            .WithSummary("Long rest applied by a DM: HP to the maximum, slots and resources restored, recovers hit dice and reduces exhaustion. Players: 403 (they request the rest with rest-requests).")
            .ProducesProblem(StatusCodes.Status403Forbidden);
    }
}
