using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Application.Archive;
using OpenTrpg.Core.Domain.Users;

namespace OpenTrpg.Core.Api.Endpoints;

/// <summary>Export and import of whole campaigns as <c>.otrpg</c> archives (phase 39B, ADR 0012).</summary>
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
            .WithSummary("Descarga la campaña como archivo .otrpg (ZIP). Solo el propietario o un administrador.")
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound)
            .ProducesProblem(StatusCodes.Status409Conflict);

        return app;
    }
}
