using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;

namespace OpenTrpg.Core.Api.Endpoints;

public static class CharacterEndpoints
{
    public static IEndpointRouteBuilder MapCharacterEndpoints(this IEndpointRouteBuilder app)
    {
        var campaigns = app.MapGroup("/api/v1/campaigns/{campaignId:guid}/characters")
            .WithTags("Characters")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        campaigns.MapGet("", async (Guid campaignId, ClaimsPrincipal user, ListCharactersHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, ct)))
            .WithName("ListCampaignCharacters")
            .WithSummary("Summary of the campaign's characters. The DMs see all; a player sees their own characters (drafts included) and the active characters of the other players, never NPCs or other players' drafts.");

        campaigns.MapGet("/{characterId:guid}", async (Guid campaignId, Guid characterId, ClaimsPrincipal user, GetCharacterSummaryHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, characterId, ct)))
            .WithName("GetCampaignCharacterSummary")
            .WithSummary("One entry of the campaign's character list, exactly as the list shows it to the caller. 404 if the character is not in the campaign or the list does not show it to the caller.");

        campaigns.MapPost("", async (Guid campaignId, CreateCharacterRequest request, ClaimsPrincipal user, CreateCharacterHandler handler, CancellationToken ct) =>
            {
                var character = await handler.HandleAsync(user.GetUserId(), campaignId, request, ct);
                return TypedResults.Created($"/api/v1/characters/{character.Id}", character);
            })
            .WithName("CreateCharacter")
            .WithSummary("Creates a draft character. A player creates their own; a DM has no characters of their own and must give ownerUserId: a player of the campaign or null for an NPC (400 if missing or if it is themselves or another DM). The optional system object goes to the game system, which validates it.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        var group = app.MapGroup("/api/v1/characters/{id:guid}")
            .WithTags("Characters")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("", async (Guid id, ClaimsPrincipal user, GetCharacterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("GetCharacter")
            .WithSummary("Full character sheet. Owner and DMs only.");

        group.MapPost("/submit", async (Guid id, ClaimsPrincipal user, SubmitCharacterHandler handler, CancellationToken ct) =>
            {
                var request = await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.Created($"/api/v1/change-requests/{request.Id}", request);
            })
            .WithName("SubmitCharacter")
            .WithSummary("The owner of a draft asks the DM to activate it (Activate request). 400 if the game system finds it unfinished (D&D 5e: no race or no class; code origin-choices-incomplete for missing creation choices).")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPost("/activate", async (Guid id, ClaimsPrincipal user, ActivateCharacterHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("ActivateCharacter")
            .WithSummary("A DM activates the character directly; the game system prepares it for play. 400 (code origin-choices-incomplete) if the game system reports missing creation choices.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPatch("/portrait", async (Guid id, SetPortraitRequest request, ClaimsPrincipal user, SetPortraitHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("SetCharacterPortrait")
            .WithSummary("Sets (or removes, with fileId: null) the character's portrait using a Portrait file of the campaign. Owner or DM.")
            .ProducesValidationProblem();

        group.MapPut("/owner", async (Guid id, SetCharacterOwnerRequest request, ClaimsPrincipal user, SetCharacterOwnerHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("SetCharacterOwner")
            .WithSummary("A DM reassigns the character to a player of the campaign ({ ownerUserId }) or turns it into an NPC ({ ownerUserId: null }), without approval.")
            .ProducesValidationProblem();

        group.MapDelete("", async (Guid id, ClaimsPrincipal user, DeleteCharacterHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteCharacter")
            .WithSummary("Deletes the character: a DM always; the owner only while it is a draft.");

        return app;
    }
}
