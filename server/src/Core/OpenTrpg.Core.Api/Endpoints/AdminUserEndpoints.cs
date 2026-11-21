using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Users;

namespace OpenTrpg.Core.Api.Endpoints;

public static class AdminUserEndpoints
{
    public static IEndpointRouteBuilder MapAdminUserEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/admin/users")
            .WithTags("Admin")
            .RequireAuthorization(AuthPolicies.Admin)
            .AddEndpointFilter<ValidationFilter>()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden);

        group.MapGet("", async ([AsParameters] ListUsersQuery query, ListUsersHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(query, ct)))
            .WithName("ListUsers")
            .WithSummary("Lista paginada de usuarios con búsqueda por email o nombre.")
            .ProducesValidationProblem();

        group.MapPost("", async (CreateUserRequest request, CreateUserHandler handler, CancellationToken ct) =>
                TypedResults.Created((string?)null, await handler.HandleAsync(request, ct)))
            .WithName("CreateUser")
            .WithSummary("Crea un usuario y le envía el correo de alta.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPatch("/{id:guid}", async (Guid id, UpdateUserRequest request, ClaimsPrincipal user, UpdateUserHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("UpdateUser")
            .WithSummary("Cambia nombre, rol o estado de un usuario.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPost("/{id:guid}/setup-email", async (Guid id, ResendSetupEmailHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(id, ct);
                return TypedResults.Accepted((string?)null);
            })
            .WithName("ResendSetupEmail")
            .WithSummary("Reenvía el correo de alta con un token nuevo (invalida el anterior).")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapGet("/export", async (Guid? campaignId, ClaimsPrincipal user, HttpContext http, ExportUsersHandler handler, CancellationToken ct) =>
            {
                var export = await handler.HandleAsync(user.GetUserId(), campaignId, ct);
                var fileName = $"opentrpg-users-{export.ExportedAt:yyyyMMdd}.json";
                http.Response.Headers.ContentDisposition = $"attachment; filename=\"{fileName}\"";
                http.Response.Headers.CacheControl = "no-store";
                return TypedResults.Json(export);
            })
            .WithName("ExportUsers")
            .WithSummary("Exporta los usuarios (o los miembros de campaignId) como JSON descargable, sin contraseñas, tokens ni ids.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPost("/import", ImportUsersAsync)
            .DisableAntiforgery()
            .Accepts<UsersExportDto>("application/json", "multipart/form-data")
            .WithName("ImportUsers")
            .WithSummary("Importa un archivo de usuarios (≤ 5 MB, ≤ 10.000). dryRun=true solo informa; sin dryRun crea los nuevos sin contraseña y, con sendEmails (por defecto true), les envía el correo de alta.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status413PayloadTooLarge);

        return app;
    }

    private static async Task<IResult> ImportUsersAsync(
        HttpRequest request, bool? dryRun, bool? sendEmails, ClaimsPrincipal user, ImportUsersHandler handler, CancellationToken ct)
    {
        var content = await RequestBodies.ReadLimitedAsync(request, UserArchiveFormat.MaxBytes, "El archivo de usuarios supera el tamaño máximo (5 MB).", ct);
        return TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), content, dryRun ?? false, sendEmails ?? true, ct));
    }
}
