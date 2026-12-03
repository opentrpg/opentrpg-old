using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Users;

namespace OpenTrpg.Core.Api.Tests.Localization;

public sealed class ProfileLanguageTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Fact]
    public async Task Patch_me_stores_keeps_and_clears_the_language()
    {
        var client = await factory.CreateClientForAsync(await factory.CreateUserAsync());

        var set = await client.PatchAsJsonAsync("/api/v1/auth/me", new { language = "es-AR" });
        Assert.Equal("es-AR", (await set.Content.ReadFromJsonAsync<UserDto>())!.Language);
        Assert.Equal("es-AR", (await client.GetFromJsonAsync<UserDto>("/api/v1/auth/me"))!.Language);

        await client.PatchAsJsonAsync("/api/v1/auth/me", new { displayName = "Renamed" });
        Assert.Equal("es-AR", (await client.GetFromJsonAsync<UserDto>("/api/v1/auth/me"))!.Language);

        var cleared = await client.PatchAsJsonAsync("/api/v1/auth/me", new { language = "" });
        Assert.Equal(HttpStatusCode.OK, cleared.StatusCode);
        Assert.Null((await client.GetFromJsonAsync<UserDto>("/api/v1/auth/me"))!.Language);
    }

    [Theory]
    [InlineData("Spanish")]
    [InlineData("es_AR")]
    [InlineData("ES")]
    [InlineData("es-ar")]
    public async Task Patch_me_rejects_malformed_languages(string language)
    {
        var client = await factory.CreateClientForAsync(await factory.CreateUserAsync());

        var response = await client.PatchAsJsonAsync("/api/v1/auth/me", new { language });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.True((await response.ReadProblemAsync()).HasFieldError("language"));
        Assert.Null((await client.GetFromJsonAsync<UserDto>("/api/v1/auth/me"))!.Language);
    }

    [Fact]
    public async Task Created_user_defaults_to_the_admin_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var email = $"default-{Guid.NewGuid():N}@example.com";

        var response = await admin.SendWithLanguageAsync(HttpMethod.Post, "/api/v1/admin/users", "es-AR,es;q=0.9", new { email, displayName = "Default", role = "User" });

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        Assert.Equal("es", (await response.Content.ReadFromJsonAsync<UserDto>())!.Language);
        Assert.Equal("Tu cuenta en OpenTRPG", factory.Emails.LastSentTo(email).Subject);
    }

    [Fact]
    public async Task Create_user_rejects_a_malformed_language()
    {
        var admin = await factory.CreateAdminClientAsync();

        var response = await admin.PostAsJsonAsync("/api/v1/admin/users", new { email = $"bad-{Guid.NewGuid():N}@example.com", displayName = "Bad", role = "User", language = "castellano" });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.True((await response.ReadProblemAsync()).HasFieldError("language"));
    }
}
