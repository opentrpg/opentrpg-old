using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Library;

namespace OpenTrpg.Core.Api.Endpoints;

public static class LibraryEndpoints
{
    public static IEndpointRouteBuilder MapLibraryEndpoints(this IEndpointRouteBuilder app)
    {
        var library = app.MapGroup("/api/v1/library")
            .WithTags("Library")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        library.MapGet("", async ([AsParameters] ListLibraryQuery query, ListLibraryHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(query, ct)))
            .WithName("ListLibrary")
            .WithSummary("Documents of the instance library (any user), with search and category.")
            .ProducesValidationProblem();

        library.MapPost("", async (CreateLibraryDocumentRequest request, ClaimsPrincipal user, CreateLibraryDocumentHandler handler, CancellationToken ct) =>
            {
                var document = await handler.HandleAsync(user.GetUserId(), request, ct);
                return TypedResults.Created($"/api/v1/library/{document.Id}", document);
            })
            .RequireAuthorization(AuthPolicies.Admin)
            .WithName("CreateLibraryDocument")
            .WithSummary("Publishes in the library a PDF uploaded as LibraryDocument. Administrators only.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        library.MapPatch("/{id:guid}", async (Guid id, UpdateLibraryDocumentRequest request, UpdateLibraryDocumentHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(id, request, ct)))
            .RequireAuthorization(AuthPolicies.Admin)
            .WithName("UpdateLibraryDocument")
            .WithSummary("Edits title, description or category. Administrators only.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        library.MapDelete("/{id:guid}", async (Guid id, DeleteLibraryDocumentHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(id, ct);
                return TypedResults.NoContent();
            })
            .RequireAuthorization(AuthPolicies.Admin)
            .WithName("DeleteLibraryDocument")
            .WithSummary("Deletes the document and its file. System documents are not deleted (400). Administrators only.")
            .ProducesProblem(StatusCodes.Status400BadRequest)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        var campaign = app.MapGroup("/api/v1/campaigns/{campaignId:guid}/library")
            .WithTags("Library")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        campaign.MapGet("", async (Guid campaignId, ClaimsPrincipal user, ListCampaignLibraryHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, ct)))
            .WithName("ListCampaignLibrary")
            .WithSummary("Documents the DMs recommend in the campaign, with their note.");

        campaign.MapPut("/{documentId:guid}", async (Guid campaignId, Guid documentId, RecommendDocumentRequest? request, ClaimsPrincipal user, RecommendDocumentHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), campaignId, documentId, request ?? new RecommendDocumentRequest(), ct);
                return TypedResults.NoContent();
            })
            .WithName("RecommendLibraryDocument")
            .WithSummary("Recommends a document in the campaign or changes its note (optional body). Requires at least DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        campaign.MapDelete("/{documentId:guid}", async (Guid campaignId, Guid documentId, ClaimsPrincipal user, RemoveRecommendationHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), campaignId, documentId, ct);
                return TypedResults.NoContent();
            })
            .WithName("RemoveLibraryRecommendation")
            .WithSummary("Removes the recommendation. Requires at least DM.")
            .ProducesProblem(StatusCodes.Status403Forbidden);

        return app;
    }
}
