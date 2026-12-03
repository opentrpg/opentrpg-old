using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Application.Users;
using OpenTrpg.Core.Api.Resources;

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
            .WithSummary("Paged list of users, searchable by email or name.")
            .ProducesValidationProblem();

        group.MapPost("", async (CreateUserRequest request, CreateUserHandler handler, CancellationToken ct) =>
                TypedResults.Created((string?)null, await handler.HandleAsync(request, ct)))
            .WithName("CreateUser")
            .WithSummary("Creates a user and sends them the welcome email.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status409Conflict);

        group.MapPatch("/{id:guid}", async (Guid id, UpdateUserRequest request, ClaimsPrincipal user, UpdateUserHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), id, request, ct)))
            .WithName("UpdateUser")
            .WithSummary("Changes a user's name, role or status.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPost("/{id:guid}/setup-email", async (Guid id, ResendSetupEmailHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(id, ct);
                return TypedResults.Accepted((string?)null);
            })
            .WithName("ResendSetupEmail")
            .WithSummary("Resends the welcome email with a new token (invalidates the previous one).")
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
            .WithSummary("Exports the users (or the members of campaignId) as downloadable JSON, without passwords, tokens or ids.")
            .ProducesProblem(StatusCodes.Status404NotFound);

        group.MapPost("/import", ImportUsersAsync)
            .DisableAntiforgery()
            .Accepts<UsersExportDto>("application/json", "multipart/form-data")
            .WithName("ImportUsers")
            .WithSummary("Imports a user file (≤ 5 MB, ≤ 10,000). dryRun=true only reports; without dryRun it creates the new users without a password and, with sendEmails (default true), sends them the welcome email.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status413PayloadTooLarge);

        return app;
    }

    private static async Task<IResult> ImportUsersAsync(
        HttpRequest request, bool? dryRun, bool? sendEmails, ClaimsPrincipal user, ImportUsersHandler handler, CancellationToken ct)
    {
        var content = await RequestBodies.ReadLimitedAsync(request, UserArchiveFormat.MaxBytes, Strings.UserArchiveTooLarge, ct);
        return TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), content, dryRun ?? false, sendEmails ?? true, ct));
    }
}
