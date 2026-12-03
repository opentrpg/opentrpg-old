using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Sessions;

namespace OpenTrpg.Core.Api.Endpoints;

public static class CampaignEndpoints
{
    public static IEndpointRouteBuilder MapCampaignEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/campaigns")
            .WithTags("Campaigns")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        group.MapGet("", async (ClaimsPrincipal user, ListMyCampaignsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), ct)))
            .WithName("ListMyCampaigns")
            .WithSummary("Campaigns the user takes part in, ordered by name.");

        group.MapPost("", async (CreateCampaignRequest request, ClaimsPrincipal user, CreateCampaignHandler handler, CancellationToken ct) =>
            {
                var campaign = await handler.HandleAsync(user.GetUserId(), request, ct);
                return TypedResults.Created($"/api/v1/campaigns/{campaign.Id}", campaign);
            })
            .WithName("CreateCampaign")
            .WithSummary("Creates a campaign; the creator becomes the owner (Owner).")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        group.MapGet("/{id:guid}", async (Guid id, ClaimsPrincipal user, GetCampaignHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("GetCampaign")
            .WithSummary("Campaign detail with its members. 404 if you are not a member.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPatch("/{id:guid}", async (Guid id, UpdateCampaignRequest request, ClaimsPrincipal user, UpdateCampaignHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("UpdateCampaign")
            .WithSummary("Changes name or description. Requires at least DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPatch("/{id:guid}/settings", async (Guid id, UpdateCampaignSettingsRequest request, ClaimsPrincipal user, UpdateCampaignSettingsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("UpdateCampaignSettings")
            .WithSummary("Changes the time zone (IANA) and the reminders (minutes before each session). Requires at least DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/{id:guid}/content-packs", async (Guid id, ClaimsPrincipal user, ListCampaignContentPacksHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("ListCampaignContentPacks")
            .WithSummary("Content packs of the campaign's system with enabled (the base pack is always active) and requires. Members.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPut("/{id:guid}/content-packs", async (Guid id, SetCampaignContentPacksRequest request, ClaimsPrincipal user, SetCampaignContentPacksHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("SetCampaignContentPacks")
            .WithSummary("Replaces the campaign's active packs ({ packIds }; the base pack is ignored). 400 unknown-pack or missing-requirement. Emits campaign.updated. Owner/DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapDelete("/{id:guid}", async (Guid id, ClaimsPrincipal user, DeleteCampaignHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteCampaign")
            .WithSummary("Deletes the campaign and all its content. Owner only.")
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/{id:guid}/members", async (Guid id, ClaimsPrincipal user, ListMembersHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("ListCampaignMembers")
            .WithSummary("Campaign members with their role.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPost("/{id:guid}/members", async (Guid id, AddMemberRequest request, ClaimsPrincipal user, InviteMemberHandler handler, CancellationToken ct) =>
                TypedResults.Accepted((string?)null, await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("InviteCampaignMember")
            .WithSummary("Invites an active user as DM or Player; they join the campaign when they accept. At least DM; only the owner can invite DMs.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound)
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapGet("/{id:guid}/invitations", async (Guid id, ClaimsPrincipal user, ListCampaignInvitationsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("ListCampaignInvitations")
            .WithSummary("Pending invitations of the campaign. At least DM.")
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapDelete("/{id:guid}/invitations/{invitationId:guid}", async (Guid id, Guid invitationId, ClaimsPrincipal user, CancelInvitationHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, invitationId, ct);
                return TypedResults.NoContent();
            })
            .WithName("CancelCampaignInvitation")
            .WithSummary("Cancels a pending invitation. At least DM.")
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPatch("/{id:guid}/members/{userId:guid}", async (Guid id, Guid userId, ChangeMemberRoleRequest request, ClaimsPrincipal user, ChangeMemberRoleHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, userId, request, ct)))
            .WithName("ChangeCampaignMemberRole")
            .WithSummary("Changes a member's role between DM and Player. Owner only. 409 if the player becoming DM has characters in the campaign.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound)
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapDelete("/{id:guid}/members/{userId:guid}", async (Guid id, Guid userId, ClaimsPrincipal user, RemoveMemberHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, userId, ct);
                return TypedResults.NoContent();
            })
            .WithName("RemoveCampaignMember")
            .WithSummary("Removes a member: the owner can remove anyone except themselves; a DM only players.")
            .ProducesProblem(StatusCodes.Status400BadRequest)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPost("/{id:guid}/leave", async (Guid id, ClaimsPrincipal user, LeaveCampaignHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("LeaveCampaign")
            .WithSummary("Leaves the campaign. The owner must transfer it first.")
            .ProducesProblem(StatusCodes.Status400BadRequest)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPost("/{id:guid}/transfer-ownership", async (Guid id, TransferOwnershipRequest request, ClaimsPrincipal user, TransferOwnershipHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("TransferCampaignOwnership")
            .WithSummary("Transfers ownership to another member; the outgoing owner becomes DM or Player. 409 if the recipient has characters in the campaign.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound)
            .ProducesProblem(StatusCodes.Status409Conflict);

        return app;
    }
}
