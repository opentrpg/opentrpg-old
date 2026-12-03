using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

public static class EncounterEndpoints
{
    public static IEndpointRouteBuilder MapEncounterEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/campaigns/{campaignId:guid}/encounter")
            .WithTags(Dnd5eModule.Tag("Encounter"))
            .RequireAuthorization()
            .RequireCampaignSystem(Dnd5eSystem.SystemId)
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("", async (Guid campaignId, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.GetAsync(user.GetUserId(), campaignId, ct)))
            .WithName("GetEncounter")
            .WithSummary("Fight in progress: round, turn and combatants in initiative order (with no fight, round 1 and an empty list). Requires at least DM.");

        group.MapDelete("", async (Guid campaignId, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.ClearAsync(user.GetUserId(), campaignId, ct)))
            .WithName("ClearEncounter")
            .WithSummary("Empties the fight: removes every combatant and goes back to round 1. Characters keep their HP. Requires at least DM.");

        group.MapPost("/end", async (Guid campaignId, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.EndAsync(user.GetUserId(), campaignId, ct)))
            .WithName("EndEncounter")
            .WithSummary("Ends the fight and leaves the table ready for the next one: allied characters (the party and the NPCs on its side) are left without initiative; creatures and the other NPCs leave. Round 1, no turn. Requires at least DM.");

        group.MapPost("/combatants", async (Guid campaignId, AddCombatantRequest request, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.AddAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("AddCombatant")
            .WithSummary("Adds an active character ({ characterId }), a creature from the compendium ({ creatureIndex, count? }), several active characters at once ({ characterIds: [...] }; those already fighting are skipped) or all the missing player characters ({ party: true }); one character or creature takes an optional name, initiative and attitude. Creatures are Enemy by default, NPCs Neutral and player characters Ally. Requires at least DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPatch("/combatants/{combatantId:guid}", async (Guid campaignId, Guid combatantId, UpdateCombatantRequest request, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.UpdateAsync(user.GetUserId(), campaignId, combatantId, request, ct)))
            .WithName("UpdateCombatant")
            .WithSummary("Changes name, initiative (null clears it), attitude (Ally, Neutral, Enemy) or image (portraitFileId of a campaign portrait; null removes it). Requires at least DM.")
            .ProducesValidationProblem();

        group.MapGet("/mine", async (Guid campaignId, ClaimsPrincipal user, EncounterInitiativeHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.GetAsync(user.GetUserId(), campaignId, ct)))
            .WithName("GetOwnCombatants")
            .WithSummary("The caller's own characters in the fight: round, whether the turns started, and each combatant's initiative (null while it waits for the roll) and whether it is their turn. Any campaign member; without a fight, round 1 and an empty list.");

        group.MapPut("/combatants/{combatantId:guid}/initiative", async (Guid campaignId, Guid combatantId, SetInitiativeRequest request, ClaimsPrincipal user, EncounterInitiativeHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.SetAsync(user.GetUserId(), campaignId, combatantId, request, ct)))
            .WithName("SetCombatantInitiative")
            .WithSummary("Sets the initiative total of a combatant ({ initiative }, -20 to 99): the player of that character, or a DM for anyone. Answers the caller's own characters in the fight, like GET /mine, and raises encounter.updated.")
            .ProducesValidationProblem();

        group.MapDelete("/combatants/{combatantId:guid}", async (Guid campaignId, Guid combatantId, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.RemoveAsync(user.GetUserId(), campaignId, combatantId, ct)))
            .WithName("RemoveCombatant")
            .WithSummary("Removes a combatant; if it was their turn, moves on to the next. Requires at least DM.");

        group.MapPost("/turn", async (Guid campaignId, EncounterTurnRequest request, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.TurnAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("EncounterTurn")
            .WithSummary("Moves to the next turn ({ direction: \"next\" }; after the last one another round starts) or back to the previous one (\"previous\"). Requires at least DM.")
            .ProducesValidationProblem();

        group.MapPost("/hit-points", async (Guid campaignId, List<CombatantHitPointsChange> request, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HitPointsAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("EncounterHitPoints")
            .WithSummary("Damage or healing (hitPointsDelta), temporary HP that do not stack (grantTemporaryHitPoints: the higher is kept) and exact values to undo (setHitPointsCurrent, setTemporaryHitPoints) for several combatants at once; with entityId the change goes to the vehicle or form the character is in (granting temporary HP to it is a 400). Damage spends temporary HP first; HP stay between 0 and the maximum. Requires at least DM.")
            .ProducesValidationProblem();

        return app;
    }
}
