using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Maps;
using OpenTrpg.Core.Domain.Maps;
using Microsoft.Net.Http.Headers;

namespace OpenTrpg.Core.Api.Endpoints;

/// <summary>Campaign maps (an image) with their pins.</summary>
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
            .WithSummary("Mapas de la campaña. Los jugadores solo ven los de visibilidad Players.");

        campaigns.MapPost("", async (Guid campaignId, CreateMapRequest request, ClaimsPrincipal user, CreateMapHandler handler, CancellationToken ct) =>
            {
                var map = await handler.HandleAsync(user.GetUserId(), campaignId, request, ct);
                return TypedResults.Created($"/api/v1/maps/{map.Id}", map);
            })
            .WithName("CreateMap")
            .WithSummary("Crea un mapa a partir de una imagen MapImage de la campaña; el servidor toma su ancho y alto. Emite map.updated. Requiere al menos DM.")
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
            .WithSummary("Mapa con sus pines; los jugadores no reciben los DmOnly ni los que quedan bajo la niebla (cobertura ≥ 140), y linkedMapId es null si el mapa enlazado no es visible para ellos (404 si el mapa es DmOnly).");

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
            .WithSummary("Borra el mapa, sus pines y su imagen. Emite map.updated. Requiere al menos DM.");

        group.MapPost("/pins", async (Guid id, CreatePinRequest request, ClaimsPrincipal user, CreatePinHandler handler, CancellationToken ct) =>
            {
                var pin = await handler.HandleAsync(user.GetUserId(), id, request, ct);
                return TypedResults.Created($"/api/v1/maps/{id}", pin);
            })
            .WithName("CreateMapPin")
            .WithSummary("Añade un pin (x, y relativos entre 0 y 1). Emite map.updated. Requiere al menos DM.")
            .ProducesValidationProblem();

        group.MapPatch("/pins/{pinId:guid}", async (Guid id, Guid pinId, UpdatePinRequest request, ClaimsPrincipal user, UpdatePinHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, pinId, request, ct)))
            .WithName("UpdateMapPin")
            .WithSummary("Edición parcial de un pin (mover, renombrar, cambiar icono o visibilidad). Emite map.updated. Requiere al menos DM.")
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
                // The URL never changes but the mask does: clients revalidate with the ETag.
                http.Response.Headers.CacheControl = "private, no-cache";
                return Results.File(fog.Png, "image/png", entityTag: new EntityTagHeaderValue(fog.ETag));
            })
            .WithName("GetMapFog")
            .WithSummary("Máscara de niebla del mapa: PNG en escala de grises (255 cubierto, 0 despejado) estirado sobre toda la imagen. 404 si el mapa no tiene niebla.")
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
            .WithSummary("Reemplaza la máscara de niebla (cuerpo: PNG en escala de grises de 8 bits, sin entrelazado, con la proporción del mapa ±2 %, como mucho 2 MB y 4096 px por lado) y activa la niebla. Con If-Match distinto del ETag actual → 412. Devuelve la nueva fogVersion. Emite map.fog.updated. Requiere al menos DM.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status412PreconditionFailed)
            .ProducesProblem(StatusCodes.Status413PayloadTooLarge);

        group.MapDelete("/fog", async (Guid id, ClaimsPrincipal user, DeleteMapFogHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), id, ct);
                return TypedResults.NoContent();
            })
            .WithName("DeleteMapFog")
            .WithSummary("Quita la niebla del mapa: todo queda visible. Emite map.fog.updated. Requiere al menos DM.");

        return app;
    }

    private static async Task<byte[]> ReadFogBodyAsync(HttpRequest request, CancellationToken cancellationToken)
    {
        var tooLarge = $"La niebla supera el tamaño máximo ({MapFog.MaxBytes / (1024 * 1024)} MB).";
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
