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
    private static void MapCompanionRoutes(RouteGroupBuilder group)
    {
        group.MapPut("/companion", async Task<Results<Ok<CharacterDetailDto>, Accepted<ChangeRequestDto>>> (
                Guid id, SetCompanionRequest request, ClaimsPrincipal user, SetCompanionHandler handler, CancellationToken ct) =>
            {
                var result = await handler.HandleAsync(user.GetUserId(), id, request, ct);
                return result.ChangeRequest is { } changeRequest
                    ? TypedResults.Accepted($"/api/v1/change-requests/{changeRequest.Id}", changeRequest)
                    : TypedResults.Ok(result.Character!);
            })
            .WithName("SetCharacterCompanion")
            .WithSummary("Chooses or renames the companion ({ beastIndex, name, ability?, archetype?, hitDiceRolled? }) among the creatures the reached feature allows. 200 if applied (the first one, a rename, or a DM); 202 with the created request if a player changes the beast.")
            .ProducesValidationProblem();

        group.MapPost("/companion/hp", async (Guid id, CompanionHpRequest request, ClaimsPrincipal user, CompanionTrackingHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.TrackHitPointsAsync(user.GetUserId(), id, request, ct)))
            .WithName("TrackCompanionHitPoints")
            .WithSummary("Companion HP without approval: { delta } (negative for damage) or { current }, between 0 and the maximum.")
            .ProducesValidationProblem();

        group.MapDelete("/companion", async (Guid id, ClaimsPrincipal user, CompanionTrackingHandler handler, CancellationToken ct) =>
            {
                await handler.DeleteAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteCharacterCompanion")
            .WithSummary("Removes the animal companion. DM only.");

        group.MapPost("/companions", async (Guid id, SetCompanionRequest request, ClaimsPrincipal user, SetCompanionHandler handler, CancellationToken ct) =>
                TypedResults.Ok((await handler.HandleAsync(user.GetUserId(), id, request, ct, add: true)).Character!))
            .WithName("AddCharacterCompanion")
            .WithSummary("Adds a companion ({ beastIndex, name, ability?, archetype?, hitDiceRolled? }) without approval, within group.maxCount and group.challengeBudget of the feature. 409 if it already has the maximum.")
            .ProducesValidationProblem();

        group.MapPut("/companions/{companionId:guid}", async Task<Results<Ok<CharacterDetailDto>, Accepted<ChangeRequestDto>>> (
                Guid id, Guid companionId, SetCompanionRequest request, ClaimsPrincipal user, SetCompanionHandler handler, CancellationToken ct) =>
            {
                var result = await handler.HandleAsync(user.GetUserId(), id, request, ct, companionId);
                return result.ChangeRequest is { } changeRequest
                    ? TypedResults.Accepted($"/api/v1/change-requests/{changeRequest.Id}", changeRequest)
                    : TypedResults.Ok(result.Character!);
            })
            .WithName("SetCharacterCompanionById")
            .WithSummary("Renames a companion, enters its hit dice roll or changes its creature, ability or archetype; like PUT /companion (202 if a player changes the creature, ability or archetype of an active character).")
            .ProducesValidationProblem();

        group.MapPost("/companions/{companionId:guid}/hp", async (Guid id, Guid companionId, CompanionHpRequest request, ClaimsPrincipal user, CompanionTrackingHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.TrackHitPointsAsync(user.GetUserId(), id, request, ct, companionId)))
            .WithName("TrackCompanionHitPointsById")
            .WithSummary("HP of a companion without approval: { delta } or { current }, between 0 and the maximum.")
            .ProducesValidationProblem();

        group.MapPut("/companions/{companionId:guid}/improvements", async (Guid id, Guid companionId, CompanionImprovementsRequest request, ClaimsPrincipal user, CompanionTrackingHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.ImproveAsync(user.GetUserId(), id, companionId, request, ct)))
            .WithName("SetCompanionImprovements")
            .WithSummary("Companion ability score improvements ({ bonuses: { str: 2 } }): 2 points per improvement the owner gained since the companion was chosen (growth.abilityImprovements withOwner). The owner adds them without approval; taking points back is for a DM.")
            .ProducesValidationProblem();

        group.MapDelete("/companions/{companionId:guid}", async (Guid id, Guid companionId, ClaimsPrincipal user, CompanionTrackingHandler handler, CancellationToken ct) =>
            {
                await handler.DeleteAsync(user.GetUserId(), id, ct, companionId);
                return TypedResults.NoContent();
            })
            .WithName("DeleteCharacterCompanionById")
            .WithSummary("Dismisses a companion: the owner or a DM, without approval.");

        group.MapPut("/items/{itemId:guid}/enhancements", async Task<Results<Ok<CharacterDetailDto>, Accepted<ChangeRequestDto>>> (
                Guid id, Guid itemId, Application.Items.SetItemEnhancementsRequest request, ClaimsPrincipal user, Application.Items.SetItemEnhancementsHandler handler, CancellationToken ct) =>
            {
                var result = await handler.HandleAsync(user.GetUserId(), id, itemId, request, ct);
                return result.ChangeRequest is { } changeRequest
                    ? TypedResults.Accepted($"/api/v1/change-requests/{changeRequest.Id}", changeRequest)
                    : TypedResults.Ok(result.Character!);
            })
            .WithName("SetItemEnhancements")
            .WithSummary("Enhancements of an inventory item ({ options: [...] }, empty to remove them). With the enhancement feature, the owner applies them directly within its limits; without it, 202 with a request for the DM. A DM applies them directly.")
            .ProducesValidationProblem();
    }
}
