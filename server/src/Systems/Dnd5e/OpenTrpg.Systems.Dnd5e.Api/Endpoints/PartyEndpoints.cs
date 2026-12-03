using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Party;
using Microsoft.AspNetCore.Mvc;
using OpenTrpg.Systems.Dnd5e.Api.Endpoints;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Campaigns;
using OpenTrpg.Systems.Dnd5e.Application.LevelGrants;
using OpenTrpg.Systems.Dnd5e.Application.Party;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

public static class PartyEndpoints
{
    public static IEndpointRouteBuilder MapPartyEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/campaigns/{campaignId:guid}/party")
            .WithTags(Dnd5eModule.Tag("Party"))
            .RequireAuthorization()
            .RequireCampaignSystem(Dnd5eSystem.SystemId)
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("", async (Guid campaignId, ClaimsPrincipal user, GetPartyHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, ct)))
            .WithName("GetParty")
            .WithSummary("Active characters of the campaign with HP, AC, conditions, death saves and spell slots. Requires at least DM.");

        group.MapPost("/rest", async (Guid campaignId, PartyRestRequest request, ClaimsPrincipal user, PartyRestHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("PartyRest")
            .WithSummary("Forced short or long rest for all active player characters or the given ones (a short rest does not spend hit dice). Cancels their pending rest requests. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapPost("/adjust", async (Guid campaignId, List<PartyAdjustment> request, ClaimsPrincipal user, PartyAdjustHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("PartyAdjust")
            .WithSummary("Damage or healing, temporary HP, conditions and maximum HP (0 removes the overridden value) of several characters at once. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapPost("/new-day", async (Guid campaignId, PartyNewDayRequest? request, ClaimsPrincipal user, PartyNewDayHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("PartyNewDay")
            .WithSummary("A new day starts for all active player characters or the given ones ({ characterIds? }): resources that recharge at Dawn or each Day recover. Emits party.newDay. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapPost("/grant-level", async (Guid campaignId, PartyLevelRequest? request, ClaimsPrincipal user, PartyLevelHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.GrantAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("PartyGrantLevel")
            .WithSummary("Grants the next level ({ characterIds? }; without a list, to all active player characters): pendingLevelUpTo = level + 1. It does not stack and does not go past 20. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapDelete("/grant-level", async (Guid campaignId, [FromBody] PartyLevelRequest? request, ClaimsPrincipal user, PartyLevelHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.RevokeAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("PartyRevokeLevel")
            .WithSummary("Withdraws the granted level that is not completed yet ({ characterIds? } optional; without a list, from all active player characters). Requires at least DM.")
            .ProducesValidationProblem();

        group.MapGet("/level-grants", async (Guid campaignId, [AsParameters] ListLevelGrantsQuery query, ClaimsPrincipal user, ListLevelGrantsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, query, ct)))
            .WithName("ListLevelGrants")
            .WithSummary("Levels granted in the campaign with their delivery state (grantedAt, seenAt, completedAt), most recent first (?limit=, 10 by default, at most 50). Revoked grants are not listed. Requires at least DM.")
            .ProducesValidationProblem();

        var rules = app.MapGroup("/campaigns/{campaignId:guid}/rules")
            .WithTags(Dnd5eModule.Tag("Campaigns"))
            .RequireAuthorization()
            .RequireCampaignSystem(Dnd5eSystem.SystemId)
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        rules.MapGet("", async (Guid campaignId, ClaimsPrincipal user, CampaignRulesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.GetAsync(user.GetUserId(), campaignId, ct)))
            .WithName("GetCampaignRules")
            .WithSummary("Optional rules of the campaign: optionalRules (the rules declared by the active packs, with enabled and values) and hitPointModes (the level-up modes of the active packs, with allowed). Members.");

        rules.MapPut("", async (Guid campaignId, UpdateCampaignRulesRequest request, ClaimsPrincipal user, CampaignRulesHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.UpdateAsync(user.GetUserId(), campaignId, request, ct)))
            .WithName("UpdateCampaignRules")
            .WithSummary("Changes the optional rules ({ optionalRules?: [{ index, enabled, values? }], hitPointModes?: [kind] }). Emits campaign.updated. Owner/DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        return app;
    }
}
