using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests.Sessions;
using OpenTrpg.Core.Application.Users;

namespace OpenTrpg.Core.Api.Tests.Localization;

public sealed class RecipientLanguageTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    private const string SetupEs = "Tu cuenta en OpenTRPG";
    private const string SetupEn = "Your OpenTRPG account";

    [Fact]
    public async Task Setup_email_follows_the_language_given_by_the_admin_not_the_admin_request()
    {
        var admin = await factory.CreateAdminClientAsync();
        var email = $"lang-{Guid.NewGuid():N}@example.com";

        var response = await admin.SendWithLanguageAsync(HttpMethod.Post, "/api/v1/admin/users", "en", new { email, displayName = "Lang", role = "User", language = "es" });

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        Assert.Equal("es", (await response.Content.ReadFromJsonAsync<UserDto>())!.Language);
        Assert.Equal(SetupEs, factory.Emails.LastSentTo(email).Subject);
    }

    [Fact]
    public async Task Resent_setup_email_ignores_the_admin_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var user = await factory.CreateUserAsync();

        var response = await admin.SendWithLanguageAsync(HttpMethod.Post, $"/api/v1/admin/users/{user.User.Id}/setup-email", "es", null);

        Assert.Equal(HttpStatusCode.Accepted, response.StatusCode);
        Assert.Equal(SetupEn, factory.Emails.LastSentTo(user.Email).Subject);
    }

    [Fact]
    public async Task Imported_users_get_the_setup_email_in_their_archive_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var spanish = $"imp-es-{Guid.NewGuid():N}@example.com";
        var plain = $"imp-none-{Guid.NewGuid():N}@example.com";
        var file = new
        {
            format = "opentrpg-users",
            version = UserArchiveFormat.Version,
            exportedAt = DateTimeOffset.UtcNow,
            users = new object[]
            {
                new { email = spanish, displayName = "Imported", role = "User", language = "es-AR" },
                new { email = plain, displayName = "Plain", role = "User" },
            },
        };
        using var body = new StringContent(JsonSerializer.Serialize(file), Encoding.UTF8, "application/json");

        var response = await admin.SendWithLanguageAsync(HttpMethod.Post, "/api/v1/admin/users/import", "es", body);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(SetupEs, factory.Emails.LastSentTo(spanish).Subject);
        Assert.Equal(SetupEn, factory.Emails.LastSentTo(plain).Subject);
        var export = (await admin.GetFromJsonAsync<UsersExportDto>("/api/v1/admin/users/export"))!;
        Assert.Equal("es-AR", export.Users.Single(u => u.Email == spanish).Language);
    }

    [Fact]
    public async Task Forgot_password_prefers_the_stored_language_over_the_request()
    {
        var user = await factory.CreateUserAsync();
        var client = await factory.CreateClientForAsync(user);
        Assert.Equal(HttpStatusCode.OK, (await client.PatchAsJsonAsync("/api/v1/auth/me", new { language = "es-AR" })).StatusCode);

        var response = await factory.CreateClient().SendWithLanguageAsync(HttpMethod.Post, "/api/v1/auth/password/forgot", "en", new { email = user.Email });

        Assert.True(response.IsSuccessStatusCode);
        Assert.Equal("Restablecer contraseña", factory.Emails.LastSentTo(user.Email).Subject);
    }

    [Fact]
    public async Task Forgot_password_without_a_stored_language_follows_the_request()
    {
        var user = await factory.CreateUserAsync();

        await factory.CreateClient().SendWithLanguageAsync(HttpMethod.Post, "/api/v1/auth/password/forgot", "es", new { email = user.Email });

        Assert.Equal("Restablecer contraseña", factory.Emails.LastSentTo(user.Email).Subject);
    }

    [Fact]
    public async Task Session_notice_uses_each_recipient_language_not_the_dm_request()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        Assert.Equal(HttpStatusCode.OK, (await scenario.Dm.Client.PatchAsJsonAsync("/api/v1/auth/me", new { language = "es" })).StatusCode);
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, "Beacon", SessionTestHelpers.FromNow(TimeSpan.FromDays(3)));
        var url = $"/api/v1/sessions/{session.Id}/notify";

        var response = await scenario.Dm.Client.SendWithLanguageAsync(HttpMethod.Post, url, "es", new { subject = "Change", message = "See you there." });

        Assert.Equal(HttpStatusCode.Accepted, response.StatusCode);
        Assert.Contains("Aviso de tu DM", factory.Emails.LastSentTo(scenario.Dm.Email).TextBody);
        Assert.Contains("Notice from your DM", factory.Emails.LastSentTo(scenario.Owner.Email).TextBody);
    }
}
