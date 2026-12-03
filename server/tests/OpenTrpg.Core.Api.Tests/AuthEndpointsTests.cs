using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Auth;
using OpenTrpg.Core.Infrastructure.Email.Templates;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.JsonWebTokens;

namespace OpenTrpg.Core.Api.Tests;

public partial class AuthEndpointsTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Fact]
    public async Task Login_with_valid_credentials_returns_tokens_and_user()
    {
        var user = await factory.CreateUserAsync();
        var client = factory.CreateClient();

        var response = await client.PostAsJsonAsync("/api/v1/auth/login", new { email = user.Email.ToUpperInvariant(), password = user.Password });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var auth = (await response.Content.ReadFromJsonAsync<AuthResponse>())!;
        Assert.False(string.IsNullOrEmpty(auth.AccessToken));
        Assert.False(string.IsNullOrEmpty(auth.RefreshToken));
        Assert.InRange(auth.AccessTokenExpiresAt, DateTimeOffset.UtcNow.AddMinutes(14), DateTimeOffset.UtcNow.AddMinutes(16));
        Assert.Equal(user.User.Id, auth.User.Id);
        Assert.Equal("User", auth.User.Role);
        Assert.NotNull(auth.User.LastLoginAt);

        var jwt = new JsonWebToken(auth.AccessToken);
        Assert.Equal("HS256", jwt.Alg);
        Assert.Equal(user.User.Id.ToString(), jwt.GetClaim("sub").Value);
        Assert.Equal(user.Email, jwt.GetClaim("email").Value);
        Assert.Equal("Test User", jwt.GetClaim("name").Value);
        Assert.Equal("User", jwt.GetClaim("role").Value);
    }

    [Fact]
    public async Task Login_with_wrong_password_or_unknown_email_returns_401_problem()
    {
        var user = await factory.CreateUserAsync();
        var client = factory.CreateClient();

        var wrongPassword = await client.PostAsJsonAsync("/api/v1/auth/login", new { email = user.Email, password = "not-the-password" });
        var unknownEmail = await client.PostAsJsonAsync("/api/v1/auth/login", new { email = "nobody@example.com", password = "whatever-123" });

        Assert.Equal(HttpStatusCode.Unauthorized, wrongPassword.StatusCode);
        Assert.Equal(401, (await wrongPassword.ReadProblemAsync()).GetProperty("status").GetInt32());
        Assert.Equal(HttpStatusCode.Unauthorized, unknownEmail.StatusCode);
    }

    [Fact]
    public async Task Login_with_missing_fields_returns_400_with_field_errors()
    {
        var response = await factory.CreateClient().PostAsJsonAsync("/api/v1/auth/login", new { email = "", password = "" });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = await response.ReadProblemAsync();
        Assert.True(problem.HasFieldError("email"));
        Assert.True(problem.HasFieldError("password"));
    }

    [Fact]
    public async Task Login_before_setting_a_password_returns_401()
    {
        var admin = await factory.CreateAdminClientAsync();
        var email = $"pending-{Guid.NewGuid():N}@example.com";
        (await admin.PostAsJsonAsync("/api/v1/admin/users", new { email, displayName = "Pending", role = "User" })).EnsureSuccessStatusCode();

        var response = await factory.CreateClient().PostAsJsonAsync("/api/v1/auth/login", new { email, password = "anything-1234" });

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Refresh_rotates_the_token_and_the_previous_one_stops_working()
    {
        var user = await factory.CreateUserAsync();
        var client = factory.CreateClient();
        var first = await client.LoginAsync(user.Email, user.Password);

        var refreshed = await client.PostAsJsonAsync("/api/v1/auth/refresh", new { refreshToken = first.RefreshToken });
        Assert.Equal(HttpStatusCode.OK, refreshed.StatusCode);
        var second = (await refreshed.Content.ReadFromJsonAsync<AuthResponse>())!;
        Assert.NotEqual(first.RefreshToken, second.RefreshToken);
        Assert.False(string.IsNullOrEmpty(second.AccessToken));

        var reused = await client.PostAsJsonAsync("/api/v1/auth/refresh", new { refreshToken = first.RefreshToken });
        Assert.Equal(HttpStatusCode.Unauthorized, reused.StatusCode);

        var afterReuse = await client.PostAsJsonAsync("/api/v1/auth/refresh", new { refreshToken = second.RefreshToken });
        Assert.Equal(HttpStatusCode.Unauthorized, afterReuse.StatusCode);
    }

    [Fact]
    public async Task Refresh_with_unknown_or_expired_token_returns_401()
    {
        var user = await factory.CreateUserAsync();
        var client = factory.CreateClient();
        var auth = await client.LoginAsync(user.Email, user.Password);

        var unknown = await client.PostAsJsonAsync("/api/v1/auth/refresh", new { refreshToken = "not-a-real-token" });
        Assert.Equal(HttpStatusCode.Unauthorized, unknown.StatusCode);

        await factory.WithDbAsync(db => db.Database.ExecuteSqlRawAsync(
            "UPDATE RefreshTokens SET ExpiresAt = '2000-01-01 00:00:00+00:00' WHERE UserId = {0}",
            user.User.Id.ToString().ToUpperInvariant()));
        var expired = await client.PostAsJsonAsync("/api/v1/auth/refresh", new { refreshToken = auth.RefreshToken });
        Assert.Equal(HttpStatusCode.Unauthorized, expired.StatusCode);
    }

    [Fact]
    public async Task Logout_revokes_the_refresh_token()
    {
        var user = await factory.CreateUserAsync();
        var client = factory.CreateClient();
        var auth = await client.LoginAsync(user.Email, user.Password);

        var anonymous = await client.PostAsJsonAsync("/api/v1/auth/logout", new { refreshToken = auth.RefreshToken });
        Assert.Equal(HttpStatusCode.Unauthorized, anonymous.StatusCode);

        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        var logout = await client.PostAsJsonAsync("/api/v1/auth/logout", new { refreshToken = auth.RefreshToken });
        Assert.Equal(HttpStatusCode.NoContent, logout.StatusCode);

        var refresh = await client.PostAsJsonAsync("/api/v1/auth/refresh", new { refreshToken = auth.RefreshToken });
        Assert.Equal(HttpStatusCode.Unauthorized, refresh.StatusCode);
    }
}
