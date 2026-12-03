using System.Text.Json;
using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using Microsoft.AspNetCore.Http.HttpResults;
using OpenTrpg.Systems.Dnd5e.Api.Endpoints;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

public static partial class Dnd5eCharacterEndpoints
{
    private static void MapSheetRoutes(RouteGroupBuilder group)
    {
        group.MapPatch("/sheet", async Task<Results<Ok<CharacterDetailDto>, Accepted<ChangeRequestDto>>> (
                Guid id, JsonElement patch, ClaimsPrincipal user, UpdateSheetHandler handler, CancellationToken ct) =>
            {
                var result = await handler.HandleAsync(user.GetUserId(), id, patch, ct);
                return result.ChangeRequest is { } request
                    ? TypedResults.Accepted($"/api/v1/change-requests/{request.Id}", request)
                    : TypedResults.Ok(result.Character!);
            })
            .WithName("UpdateCharacterSheet")
            .WithSummary("Edits the sheet: 200 if applied (DM or owner of a draft); 202 with the created request if it needs DM approval. 400 if the edit is not valid (unknown or disabled content, a spell under a class below the level it casts from).")
            .ProducesValidationProblem();

        group.MapGet("/origin-choices", async (Guid id, ClaimsPrincipal user, OriginChoicesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.GetAsync(user.GetUserId(), id, ct)))
            .WithName("GetOriginChoices")
            .WithSummary("The character's race, subrace and background choices (ability bonuses, skills, languages, tools, cantrip, feat, traits such as draconic ancestry) and the level 1 choices of its starting class (key class.<key>, source class) with their options, what is already chosen and whether they are complete.");

        group.MapPut("/origin-choices", async (Guid id, SaveOriginChoicesRequest request, ClaimsPrincipal user, OriginChoicesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.SaveAsync(user.GetUserId(), id, request, ct)))
            .WithName("SaveOriginChoices")
            .WithSummary("Saves answers ({ choices: [{ key, selected }] }; selected null or [] clears it) and applies their effects to the sheet. Owner of a draft or DM, without approval; 409 for the owner of an active character.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPatch("/combat", async (Guid id, CombatUpdateRequest request, ClaimsPrincipal user, UpdateCombatHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("UpdateCharacterCombat")
            .WithSummary("Combat tracking without approval: HP, temporary HP, death saves, exhaustion, conditions, inspiration and, to undo damage that ended it, concentration (concentratingOnSpellIndex; 400 at 0 HP or if the spell does not exist).")
            .ProducesValidationProblem();

        group.MapPost("/damage", async (Guid id, DamageRequest request, ClaimsPrincipal user, ApplyDamageHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("ApplyCharacterDamage")
            .WithSummary("Applies damage ({ amount }) without approval: temporary HP first. Returns { character, outcome }; if it was concentrating, outcome.concentrationCheckDc = max(10, damage/2) or, at 0 HP, concentrationEnded: true.")
            .ProducesValidationProblem();

        group.MapPost("/revive", async (Guid id, ClaimsPrincipal user, ReviveCharacterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("ReviveCharacter")
            .WithSummary("Returns a dead character to life (DM or Owner only): clears death saves and leaves 1 HP. 400 if the character is not dead; 403 for a player.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);
    }
}
