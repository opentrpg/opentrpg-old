using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Maps;
using OpenTrpg.Core.Domain.Maps;
using Microsoft.Net.Http.Headers;
using OpenTrpg.Core.Api.Resources;

namespace OpenTrpg.Core.Api.Endpoints;

public static class MapEndpoints
{
    public static IEndpointRouteBuilder MapMapEndpoints(this IEndpointRouteBuilder app)
    {
        var campaigns = app.MapGroup("/api/v1/campaigns/{campaignId:guid}/maps")
            .WithTags("Maps")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status404NotFound);

        campaigns.MapGet("", async (Guid campaignId, ClaimsPrincipal user, ListMapsHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), campaignId, ct)))
            .WithName("ListMaps")
            .WithSummary("Maps of the campaign. Players only see those with Players visibility.");

        campaigns.MapPost("", async (Guid campaignId, CreateMapRequest request, ClaimsPrincipal user, CreateMapHandler handler, CancellationToken ct) =>
            {
                var map = await handler.HandleAsync(user.GetUserId(), campaignId, request, ct);
                return TypedResults.Created($"/api/v1/maps/{map.Id}", map);
            })
            .WithName("CreateMap")
            .WithSummary("Creates a map from a MapImage image of the campaign; the server takes its width and height. With startCovered (default true) the map starts under a fully covered fog mask, so players see nothing until the DM reveals it. Emits map.updated. Requires at least DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status403Forbidden);

        var group = app.MapGroup("/api/v1/maps/{id:guid}")
            .WithTags("Maps")
            .RequireAuthorization()
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("", async (Guid id, ClaimsPrincipal user, GetMapHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, ct)))
            .WithName("GetMap")
            .WithSummary("Map with its pins; players do not receive the DmOnly ones nor those under the fog (coverage ≥ 140), and linkedMapId is null if the linked map is not visible to them (404 if the map is DmOnly).");

        group.MapPatch("", async (Guid id, UpdateMapRequest request, ClaimsPrincipal user, UpdateMapHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("UpdateMap")
            .WithSummary("Cambia nombre, visibilidad, orden o imagen. Emite map.updated. Requiere al menos DM.")
            .ProducesValidationProblem();

        group.MapDelete("", async (Guid id, ClaimsPrincipal user, DeleteMapHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteMap")
            .WithSummary("Deletes the map, its pins and its image. Emits map.updated. Requires at least DM.");

        group.MapPost("/pins", async (Guid id, CreatePinRequest request, ClaimsPrincipal user, CreatePinHandler handler, CancellationToken ct) =>
            {
                var pin = await handler.HandleAsync(user.GetUserId(), id, request, ct);
                return TypedResults.Created($"/api/v1/maps/{id}", pin);
            })
            .WithName("CreateMapPin")
            .WithSummary("Adds a pin (x, y relative, between 0 and 1). Emits map.updated. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapPatch("/pins/{pinId:guid}", async (Guid id, Guid pinId, UpdatePinRequest request, ClaimsPrincipal user, UpdatePinHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, pinId, request, ct)))
            .WithName("UpdateMapPin")
            .WithSummary("Partial edit of a pin (move, rename, change icon or visibility). Emits map.updated. Requires at least DM.")
            .ProducesValidationProblem();

        group.MapDelete("/pins/{pinId:guid}", async (Guid id, Guid pinId, ClaimsPrincipal user, DeletePinHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, pinId, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteMapPin")
            .WithSummary("Borra un pin. Emite map.updated. Requiere al menos DM.");

        group.MapGet("/fog", async (Guid id, ClaimsPrincipal user, HttpContext http, GetMapFogHandler handler, CancellationToken ct) =>
            {
                var fog = await handler.HandleAsync(user.GetUserId(), id, ct);
                http.Response.Headers.CacheControl = "private, no-cache";
                return Results.File(fog.Png, "image/png", entityTag: new EntityTagHeaderValue(fog.ETag));
            })
            .WithName("GetMapFog")
            .WithSummary("Fog mask of the map: grayscale PNG (255 covered, 0 clear) stretched over the whole image. 404 if the map has no fog.")
            .Produces(StatusCodes.Status200OK, contentType: "image/png");

        group.MapPut("/fog", async (Guid id, HttpRequest request, ClaimsPrincipal user, PutMapFogHandler handler, CancellationToken ct) =>
            {
                var ifMatch = request.Headers.IfMatch.ToString();
                var version = await handler.HandleAsync(user.GetUserId(), id, await ReadFogBodyAsync(request, ct), ifMatch, ct);
                request.HttpContext.Response.Headers.ETag = MapFogETag.For(version.FogVersion);
                return TypedResults.Ok(version);
            })
            .Accepts<byte[]>("image/png")
            .WithName("PutMapFog")
            .WithSummary("Replaces the fog mask (body: 8-bit grayscale PNG, non-interlaced, with the map's aspect ratio +/-2 %, at most 2 MB and 4096 px per side) and enables the fog. With an If-Match different from the current ETag => 412. Returns the new fogVersion. Emits map.fog.updated. Requires at least DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status412PreconditionFailed)
            .ProducesProblem(StatusCodes.Status413PayloadTooLarge);

        group.MapDelete("/fog", async (Guid id, ClaimsPrincipal user, DeleteMapFogHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteMapFog")
            .WithSummary("Removes the map's fog: everything becomes visible. Emits map.fog.updated. Requires at least DM.");

        return app;
    }

    private static async Task<byte[]> ReadFogBodyAsync(HttpRequest request, CancellationToken cancellationToken)
    {
        var tooLarge = string.Format(Strings.FogTooLarge, MapFog.MaxBytes / (1024 * 1024));
        if (request.ContentLength > MapFog.MaxBytes)
        {
            throw AppException.PayloadTooLarge(tooLarge);
        }

        using var body = new MemoryStream();
        var chunk = new byte[64 * 1024];
        int read;
        while ((read = await request.Body.ReadAsync(chunk, cancellationToken)) > 0)
        {
            if (body.Length + read > MapFog.MaxBytes)
            {
                throw AppException.PayloadTooLarge(tooLarge);
            }

            body.Write(chunk, 0, read);
        }

        return body.ToArray();
    }
}
