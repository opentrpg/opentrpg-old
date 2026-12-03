using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Api.Endpoints;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.LevelGrants;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

public static class LevelUpEndpoints
{
    public static IEndpointRouteBuilder MapLevelUpEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/characters/{id:guid}/level-up")
            .WithTags(Dnd5eModule.Tag("LevelUp"))
            .RequireAuthorization()
            .RequireCharacterSystem(Dnd5eSystem.SystemId)
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound)
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapGet("", async (Guid id, string? classIndex, ClaimsPrincipal user, GetLevelUpPlanHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, classIndex, ct)))
            .WithName("GetLevelUpPlan")
            .WithSummary("Plan of the level-up in a class (?classIndex=, the main one by default): possible classes with multiclass requirements, hit die, automatic features, choices with their options and spell limits. Owner with a granted level (409 otherwise) or DM.")
            .ProducesValidationProblem();

        group.MapPost("", async (Guid id, LevelUpRequest request, ClaimsPrincipal user, ApplyLevelUpHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("ApplyLevelUp")
            .WithSummary("Applies the level-up ({ classIndex, hitPointsRolled, choices: [{ key, selected, replaced? }] }) and returns the sheet. 400 if the roll or the choices are not valid; 409 without a granted level.")
            .ProducesValidationProblem();

        group.MapPost("/seen", async (Guid id, ClaimsPrincipal user, MarkLevelGrantSeenHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("MarkLevelGrantSeen")
            .WithSummary("The player saw the granted level (To do entry, notification or level-up wizard opened). Idempotent: the first time is kept, and without an open grant it does nothing. Emits levelUp.seen to the DMs. Player of the character only.");

        return app;
    }
}
