using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

public static class EntityCampaignEndpoints
{
    public static IEndpointRouteBuilder MapEntityCampaignEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/campaigns/{campaignId:guid}/entities")
            .WithTags(Dnd5eModule.Tag("Vehicles"))
            .RequireAuthorization()
            .RequireCampaignSystem(Dnd5eSystem.SystemId)
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/open-seats", async (Guid campaignId, ClaimsPrincipal user, EntityOpenSeats handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.ListAsync(user.GetUserId(), campaignId, ct)))
            .WithName("ListOpenEntitySeats")
            .WithSummary("Active vehicles of the campaign with at least one free seat the owner's level allows: [{ entityId, name, ownerCharacterId, ownerCharacterName, kind, seats[{ key, role, sizes, fromLevel }] }], no stats. Any campaign member; size and level are checked on entering.");

        return app;
    }
}
