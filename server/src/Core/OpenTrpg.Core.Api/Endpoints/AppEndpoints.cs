using OpenTrpg.Core.Application.Releases;
using Microsoft.Net.Http.Headers;

namespace OpenTrpg.Core.Api.Endpoints;

public sealed record AppInfoResponse(string Name, string Version);

public static class AppEndpoints
{
    public static string ApiVersion { get; } = typeof(AppEndpoints).Assembly.GetName().Version?.ToString(3) ?? "0.0.0";

    public static IEndpointRouteBuilder MapAppEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/app").WithTags("App").AllowAnonymous();

        group.MapGet("/info", () => TypedResults.Ok(new AppInfoResponse("opentrpg-api", ApiVersion)))
            .WithName("GetAppInfo")
            .WithSummary("API name and version. The client uses it to check connectivity.");

        group.MapGet("/latest", async (HttpContext http, GetLatestReleaseHandler handler, CancellationToken ct) =>
            {
                http.Response.Headers.CacheControl = "no-cache";
                var latest = await handler.HandleAsync(ct);
                return latest is null ? Results.NoContent() : Results.Ok(latest);
            })
            .Produces<LatestReleaseDto>()
            .Produces(StatusCodes.Status204NoContent)
            .WithName("GetLatestRelease")
            .WithSummary("Latest APK version by build number (200), or 204 if none has been published. Anonymous.");

        group.MapGet("/download/{buildNumber:int}", async (int buildNumber, HttpContext http, DownloadReleaseHandler handler, CancellationToken ct) =>
            {
                var file = await handler.HandleAsync(buildNumber, ct);

                http.Response.Headers.CacheControl = "public, max-age=86400";
                http.Response.Headers.XContentTypeOptions = "nosniff";
                return Results.File(
                    file.Content,
                    file.ContentType,
                    fileDownloadName: file.FileName,
                    lastModified: file.LastModified,
                    entityTag: new EntityTagHeaderValue(file.ETag),
                    enableRangeProcessing: true);
            })
            .Produces(StatusCodes.Status200OK, contentType: "application/vnd.android.package-archive")
            .Produces(StatusCodes.Status206PartialContent, contentType: "application/vnd.android.package-archive")
            .ProducesProblem(StatusCodes.Status404NotFound)
            .WithName("DownloadRelease")
            .WithSummary("Anonymous download of the APK for a build number (Content-Disposition opentrpg-{version}.apk, supports Range).");

        return app;
    }
}
