using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

/// <summary>The fight in progress of a campaign (phase 45): initiative, turns and hit points. DMs only.</summary>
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
            .WithSummary("Combate en curso: ronda, turno y combatientes en orden de iniciativa (sin combate, ronda 1 y lista vacía). Requiere al menos DM.");

        group.MapDelete("", async (Guid campaignId, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.ClearAsync(user.GetUserId(), campaignId, ct)))
            .WithName("ClearEncounter")
            .WithSummary("Vacía el combate: quita a todos los combatientes y vuelve a la ronda 1. Los personajes conservan sus PG. Requiere al menos DM.");

        group.MapPost("/end", async (Guid campaignId, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.EndAsync(user.GetUserId(), campaignId, ct)))
            .WithName("EndEncounter")
            .WithSummary("Termina el combate y deja la mesa lista para el siguiente: los personajes aliados (el grupo y los PNJ de su lado) se quedan sin iniciativa; las criaturas y los demás PNJ salen. Ronda 1, sin turno. Requiere al menos DM.");

        group.MapPost("/combatants", async (Guid campaignId, AddCombatantRequest request, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.AddAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("AddCombatant")
            .WithSummary("Añade un personaje activo ({ characterId }), una criatura del compendio ({ creatureIndex, count? }) o todos los personajes de jugadores que faltan ({ party: true }) con nombre, iniciativa y actitud opcionales. Las criaturas son Enemy por defecto, los PNJ Neutral y los personajes de jugadores Ally. Requiere al menos DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPatch("/combatants/{combatantId:guid}", async (Guid campaignId, Guid combatantId, UpdateCombatantRequest request, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.UpdateAsync(user.GetUserId(), campaignId, combatantId, request, ct)))
            .WithName("UpdateCombatant")
            .WithSummary("Cambia nombre, iniciativa (null la borra), actitud (Ally, Neutral, Enemy) o imagen (portraitFileId de un retrato de la campaña; null la quita). Requiere al menos DM.")
            .ProducesValidationProblem();

        group.MapDelete("/combatants/{combatantId:guid}", async (Guid campaignId, Guid combatantId, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.RemoveAsync(user.GetUserId(), campaignId, combatantId, ct)))
            .WithName("RemoveCombatant")
            .WithSummary("Saca a un combatiente; si era su turno, pasa al siguiente. Requiere al menos DM.");

        group.MapPost("/turn", async (Guid campaignId, EncounterTurnRequest request, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.TurnAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("EncounterTurn")
            .WithSummary("Pasa al turno siguiente ({ direction: \"next\" }; tras el último empieza otra ronda) o vuelve al anterior (\"previous\"). Requiere al menos DM.")
            .ProducesValidationProblem();

        group.MapPost("/hit-points", async (Guid campaignId, List<CombatantHitPointsChange> request, ClaimsPrincipal user, EncounterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HitPointsAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("EncounterHitPoints")
            .WithSummary("Daño o curación (hitPointsDelta), PG temporales que no se acumulan (grantTemporaryHitPoints: queda el mayor) y valores exactos para deshacer (setHitPointsCurrent, setTemporaryHitPoints) de varios combatientes a la vez. El daño gasta primero los temporales; los PG quedan entre 0 y el máximo. Requiere al menos DM.")
            .ProducesValidationProblem();

        return app;
    }
}
