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
    private static void MapChoiceAndActionRoutes(RouteGroupBuilder group)
    {
        group.MapGet("/spell-preparation", async (Guid id, ClaimsPrincipal user, SpellPreparationHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.GetAsync(user.GetUserId(), id, ct)))
            .WithName("GetSpellPreparation")
            .WithSummary("Spell preparation: pending and reason, and for each class that prepares, its maximum, the always prepared, the prepared and the candidates.");

        group.MapPost("/spell-preparation", async (Guid id, PrepareSpellsRequest request, ClaimsPrincipal user, SpellPreparationHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.PrepareAsync(user.GetUserId(), id, request, ct)))
            .WithName("PrepareSpells")
            .WithSummary("Prepares spells ({ classes: [{ classIndex, spells: [index] }] }) without DM approval. Validates maximum and candidates (no cantrips or always prepared) and clears the pending one. The owner of an active character only with the preparation pending (409); the DM always.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPost("/spell-preparation/keep", async (Guid id, ClaimsPrincipal user, SpellPreparationHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.KeepAsync(user.GetUserId(), id, ct)))
            .WithName("KeepSpellPreparation")
            .WithSummary("Keeps the current preparation if it is still valid (400 with the reason if the maximum dropped or some spell is no longer a candidate) and clears the pending one.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapGet("/invalid-choices", async (Guid id, ClaimsPrincipal user, InvalidChoicesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.GetAsync(user.GetUserId(), id, ct)))
            .WithName("GetInvalidChoices")
            .WithSummary("Options and feats whose requirements are no longer met, with the choice to replace each one (key replace.<index>).");

        group.MapPost("/invalid-choices", async (Guid id, ReplaceInvalidChoicesRequest request, ClaimsPrincipal user, InvalidChoicesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.ReplaceAsync(user.GetUserId(), id, request, ct)))
            .WithName("ReplaceInvalidChoices")
            .WithSummary("Replaces the invalid choices ({ choices: [{ key: \"replace.<index>\", selected: [\"new\"] }] }; feats: { feat, ability }). Owner or DM, without approval. 409 if there is nothing to replace.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapGet("/retraining", async (Guid id, ClaimsPrincipal user, RetrainingHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.GetAsync(user.GetUserId(), id, ct)))
            .WithName("GetRetraining")
            .WithSummary("Ability improvements and feats already chosen that can be changed, with the feats available for each one.");

        group.MapPost("/retraining", async Task<Results<Ok<CharacterDetailDto>, Accepted<ChangeRequestDto>>> (
                Guid id, RetrainRequest request, ClaimsPrincipal user, RetrainingHandler handler, CancellationToken ct) =>
            {
                var result = await handler.RetrainAsync(user.GetUserId(), id, request, ct);
                return result.ChangeRequest is { } changeRequest
                    ? TypedResults.Accepted($"/api/v1/change-requests/{changeRequest.Id}", changeRequest)
                    : TypedResults.Ok(result.Character!);
            })
            .WithName("Retrain")
            .WithSummary("Changes an ability improvement or feat already chosen ({ choiceId, asi: {\"str\":2} } or { choiceId, feat, ability }). DM and owner of a draft: at once; owner of an active character: creates a request for the DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status404NotFound);

        var classActions = group.MapGroup("/class-actions").ProducesProblem(StatusCodes.Status400BadRequest);

        classActions.MapPost(string.Empty, async (Guid id, PanelActionRequest request, ClaimsPrincipal user, PanelActionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("ClassActionRun")
            .WithSummary("Runs a panel row of the character's class or subclass ({ classIndex, row, params }): its cost, then its effects in order. Returns { character, results }. 400 if the row does not exist at the class level, cannot run, or a resource, slot or rolled value is missing.");

        classActions.MapPost($"/{ClassActionHandler.Rage}", async (Guid id, ClaimsPrincipal user, ClassActionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.RageAsync(user.GetUserId(), id, ct)))
            .WithName("ClassActionRage")
            .WithSummary("Barbarian: enters rage (spends a use of Rage). 400 if not a barbarian or no uses remain.");

        classActions.MapPost($"/{ClassActionHandler.LayOnHands}", async (Guid id, LayOnHandsRequest request, ClaimsPrincipal user, ClassActionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.LayOnHandsAsync(user.GetUserId(), id, request, ct)))
            .WithName("ClassActionLayOnHands")
            .WithSummary("Paladin: Lay on Hands ({ amount, targetSelf = true }). Subtracts from the pool and, if targetSelf, heals the character without exceeding the maximum.")
            .ProducesValidationProblem();

        classActions.MapPost($"/{ClassActionHandler.DivineSmite}", async (Guid id, DivineSmiteRequest request, ClaimsPrincipal user, ClassActionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.DivineSmiteAsync(user.GetUserId(), id, request, ct)))
            .WithName("ClassActionDivineSmite")
            .WithSummary("Paladin: Divine Smite ({ slotLevel }). Spends the slot and returns { character, damageDice } (2d8 at level 1, +1d8 per level, max 5d8).")
            .ProducesValidationProblem();

        classActions.MapPost($"/{ClassActionHandler.ArcaneRecovery}", async (Guid id, ArcaneRecoveryRequest request, ClaimsPrincipal user, ClassActionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.ArcaneRecoveryAsync(user.GetUserId(), id, request, ct)))
            .WithName("ClassActionArcaneRecovery")
            .WithSummary("Wizard: Arcane Recovery ({ slotLevels: [..] }). Sum ≤ half the wizard level (rounded up), no slot > 5; once per long rest.")
            .ProducesValidationProblem();

        classActions.MapPost($"/{ClassActionHandler.NaturalRecovery}", async (Guid id, ArcaneRecoveryRequest request, ClaimsPrincipal user, ClassActionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.NaturalRecoveryAsync(user.GetUserId(), id, request, ct)))
            .WithName("ClassActionNaturalRecovery")
            .WithSummary("Circle of the Land druid (level 2+): Natural Recovery ({ slotLevels: [..] }). Sum ≤ half the druid level (rounded up), no slot of level 6+; once per long rest.")
            .ProducesValidationProblem();

        classActions.MapPost($"/{ClassActionHandler.HitPointCast}", async (Guid id, HitPointCastRequest request, ClaimsPrincipal user, ClassActionHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HitPointCastAsync(user.GetUserId(), id, request, ct)))
            .WithName("ClassActionHitPointCast")
            .WithSummary("Cast with HP (pack class with progression hitPoints): { classIndex, spellLevel }. Spends a use of the class resource and the HP of its table; 400 if no uses or HP remain or the level exceeds the maximum. Returns { character, hitPointsLost }.")
            .ProducesValidationProblem();

        classActions.MapPost("/{action}", IResult (string action) => throw ClassActionHandler.UnknownAction(action))
            .WithName("ClassActionUnknown")
            .WithSummary("Unknown class action: 404.")
            .ExcludeFromDescription();
    }
}
