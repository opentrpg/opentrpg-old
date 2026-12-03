using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Application.Archive;
using OpenTrpg.Core.Domain.Users;
using OpenTrpg.Core.Api.Resources;

namespace OpenTrpg.Core.Api.Endpoints;

public static class CampaignArchiveEndpoints
{
    public static IEndpointRouteBuilder MapCampaignArchiveEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/campaigns")
            .WithTags("Campaigns")
            .RequireAuthorization()
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        group.MapGet("/{id:guid}/export", async (Guid id, ClaimsPrincipal user, HttpContext http, ExportCampaignHandler handler, CancellationToken ct) =>
            {
                var archive = await handler.HandleAsync(user.GetUserId(), user.IsInRole(nameof(UserRole.Admin)), id, ct);
                http.Response.Headers.CacheControl = "no-store";
                return Results.File(archive.Content, "application/zip", archive.FileName);
            })
            .Produces(StatusCodes.Status200OK, contentType: "application/zip")
            .WithName("ExportCampaign")
            .WithSummary("Downloads the campaign as an .otrpg file (ZIP). Owner or administrator only.")
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound)
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPost("/import", ImportAsync)
            .DisableAntiforgery()
            .Accepts<IFormFile>("multipart/form-data", "application/zip", "application/octet-stream")
            .Produces<CampaignArchivePreviewDto>()
            .Produces<CampaignArchiveImportResultDto>(StatusCodes.Status201Created)
            .WithName("ImportCampaign")
            .WithSummary("Imports an .otrpg file as a new campaign of the user (multipart, field file). dryRun=true returns the preview without writing anything; if content packs are missing, allowMissingPacks=true is required.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status413PayloadTooLarge);

        return app;
    }

    private static async Task<IResult> ImportAsync(
        HttpRequest request,
        bool? dryRun,
        bool? allowMissingPacks,
        ClaimsPrincipal user,
        ICampaignArchiveLimits limits,
        ImportCampaignHandler handler,
        CancellationToken cancellationToken)
    {
        var tooLarge = string.Format(Strings.ArchiveTooLarge, limits.MaxArchiveBytes / (1024 * 1024));
        var path = Path.Combine(Path.GetTempPath(), $"opentrpg-upload-{Guid.NewGuid():N}{CampaignArchiveFormat.FileExtension}");
        await using var archive = new FileStream(
            path, FileMode.CreateNew, FileAccess.ReadWrite, FileShare.None, 81_920, FileOptions.Asynchronous | FileOptions.DeleteOnClose);
        await RequestBodies.CopyLimitedAsync(request, archive, limits.MaxArchiveBytes, tooLarge, cancellationToken);
        archive.Position = 0;

        var outcome = await handler.HandleAsync(
            user.GetUserId(), user.IsInRole(nameof(UserRole.Admin)), archive, dryRun ?? false, allowMissingPacks ?? false, cancellationToken);
        return outcome.Result is { } result
            ? TypedResults.Created($"/api/v1/campaigns/{result.CampaignId}", result)
            : TypedResults.Ok(outcome.Preview);
    }
}
