using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Users;
using OpenTrpg.Core.Infrastructure.Email.Templates;

namespace OpenTrpg.Core.Api.Tests;

public partial class AdminUserEndpointsTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Fact]
    public async Task Create_user_sends_setup_email_whose_token_sets_the_password()
    {
        var admin = await factory.CreateAdminClientAsync();
        var email = $"New.Player-{Guid.NewGuid():N}@Example.com";

        var response = await admin.PostAsJsonAsync("/api/v1/admin/users", new { email, displayName = "  New Player ", role = "User" });

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var created = (await response.Content.ReadFromJsonAsync<UserDto>())!;
        Assert.Equal(email.ToLowerInvariant(), created.Email);
        Assert.Equal("New Player", created.DisplayName);
        Assert.Equal("User", created.Role);
        Assert.True(created.IsActive);
        Assert.False(created.HasPassword);
        Assert.Null(created.LastLoginAt);

        var message = factory.Emails.LastSentTo(created.Email);
        Assert.Equal(AccountEmailTemplates.SetupSubject, message.Subject);
        Assert.Contains("48 hours", message.TextBody);
        Assert.Contains("set-password?token=", message.HtmlBody);

        var client = factory.CreateClient();
        var set = await client.PostAsJsonAsync("/api/v1/auth/password/set", new { token = FakeEmailSender.ExtractToken(message), password = "a-good-password" });
        Assert.Equal(HttpStatusCode.NoContent, set.StatusCode);

        var auth = await client.LoginAsync(created.Email, "a-good-password");
        Assert.True(auth.User.HasPassword);
    }

    [Fact]
    public async Task Create_user_with_existing_email_returns_409()
    {
        var admin = await factory.CreateAdminClientAsync();
        var user = await factory.CreateUserAsync();

        var response = await admin.PostAsJsonAsync("/api/v1/admin/users", new { email = user.Email.ToUpperInvariant(), displayName = "Dup", role = "User" });

        Assert.Equal(HttpStatusCode.Conflict, response.StatusCode);
        Assert.Equal(409, (await response.ReadProblemAsync()).GetProperty("status").GetInt32());
    }

    [Fact]
    public async Task Create_user_validates_fields()
    {
        var admin = await factory.CreateAdminClientAsync();

        var response = await admin.PostAsJsonAsync("/api/v1/admin/users", new { email = "not-an-email", displayName = "", role = "Superuser" });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = await response.ReadProblemAsync();
        Assert.True(problem.HasFieldError("email"));
        Assert.True(problem.HasFieldError("displayName"));
        Assert.True(problem.HasFieldError("role"));
    }

    [Fact]
    public async Task Regular_user_gets_403_and_anonymous_gets_401_on_admin_endpoints()
    {
        var user = await factory.CreateUserAsync();
        var client = await factory.CreateClientForAsync(user);

        Assert.Equal(HttpStatusCode.Forbidden, (await client.GetAsync("/api/v1/admin/users")).StatusCode);
        Assert.Equal(
            HttpStatusCode.Forbidden,
            (await client.PostAsJsonAsync("/api/v1/admin/users", new { email = "x@example.com", displayName = "X", role = "User" })).StatusCode);
        Assert.Equal(
            HttpStatusCode.Forbidden,
            (await client.PatchAsJsonAsync($"/api/v1/admin/users/{user.User.Id}", new { role = "Admin" })).StatusCode);
        Assert.Equal(
            HttpStatusCode.Forbidden,
            (await client.PostAsync($"/api/v1/admin/users/{user.User.Id}/setup-email", null)).StatusCode);

        Assert.Equal(HttpStatusCode.Unauthorized, (await factory.CreateClient().GetAsync("/api/v1/admin/users")).StatusCode);
    }
}
