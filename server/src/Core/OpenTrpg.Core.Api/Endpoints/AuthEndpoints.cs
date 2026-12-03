using System.Security.Claims;
using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Filters;
using OpenTrpg.Core.Api.Hosting;
using OpenTrpg.Core.Application.Auth;

namespace OpenTrpg.Core.Api.Endpoints;

public static class AuthEndpoints
{
    public static IEndpointRouteBuilder MapAuthEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/v1/auth")
            .WithTags("Auth")
            .WithoutResponseCompression()
            .AddEndpointFilter<ValidationFilter>();

        group.MapPost("/login", async (LoginRequest request, LoginHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(request, ct)))
            .AllowAnonymous()
            .RequireRateLimiting(RateLimitingSetup.LoginPolicy)
            .AddEndpointFilter<LoginAccountRateLimitFilter>()
            .WithName("Login")
            .WithSummary("Signs in with email and password. 429 after too many attempts per IP or per account.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status429TooManyRequests);

        group.MapPost("/refresh", async (RefreshRequest request, RefreshHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(request, ct)))
            .AllowAnonymous()
            .WithName("RefreshToken")
            .WithSummary("Rotates the refresh token and issues a new access token.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        group.MapPost("/logout", async (LogoutRequest request, ClaimsPrincipal user, LogoutHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(user.GetUserId(), request, ct);
                return TypedResults.NoContent();
            })
            .RequireAuthorization()
            .WithName("Logout")
            .WithSummary("Revokes the given refresh token.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        group.MapPost("/password/forgot", async (ForgotPasswordRequest request, ForgotPasswordHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(request, ct);
                return TypedResults.Accepted((string?)null);
            })
            .AllowAnonymous()
            .WithName("ForgotPassword")
            .WithSummary("Sends a link to reset the password. Always responds 202.")
            .ProducesValidationProblem();

        group.MapPost("/password/set", async (SetPasswordRequest request, SetPasswordHandler handler, CancellationToken ct) =>
            {
                await handler.HandleAsync(request, ct);
                return TypedResults.NoContent();
            })
            .AllowAnonymous()
            .WithName("SetPassword")
            .WithSummary("Sets the password with a welcome or reset token.")
            .ProducesValidationProblem();

        group.MapGet("/me", async (ClaimsPrincipal user, GetMeHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), ct)))
            .RequireAuthorization()
            .WithName("GetMe")
            .WithSummary("Usuario autenticado.")
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        group.MapPatch("/me", async (UpdateProfileRequest request, ClaimsPrincipal user, UpdateProfileHandler handler, CancellationToken ct) =>
                TypedResults.Ok(await handler.HandleAsync(user.GetUserId(), request, ct)))
            .RequireAuthorization()
            .WithName("UpdateMe")
            .WithSummary("Edits the display name, whether the user receives emails (notificationsEnabled) and the email language (language, empty string clears it).")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status401Unauthorized);

        return app;
    }
}
