using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Application.Users;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests.Archive;

public partial class UserArchiveEndpointsTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    private const string ExportUrl = "/api/v1/admin/users/export";

    private const string ImportUrl = "/api/v1/admin/users/import";

    [Fact]
    public async Task Export_never_contains_password_hashes_tokens_last_login_or_ids()
    {
        var admin = await factory.CreateAdminClientAsync();
        var user = await factory.CreateUserAsync();
        await factory.CreateClientForAsync(user);
        string hash = string.Empty;
        var tokenHashes = new List<string>();
        await factory.WithDbAsync(async db =>
        {
            hash = (await db.Users.SingleAsync(u => u.Id == user.User.Id)).PasswordHash!;
            tokenHashes.AddRange(await db.RefreshTokens.Where(t => t.UserId == user.User.Id).Select(t => t.TokenHash).ToListAsync());
            tokenHashes.AddRange(await db.PasswordTokens.Where(t => t.UserId == user.User.Id).Select(t => t.TokenHash).ToListAsync());
        });
        Assert.NotEmpty(tokenHashes);

        var response = await admin.GetAsync(ExportUrl);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("application/json", response.Content.Headers.ContentType?.MediaType);
        Assert.StartsWith("attachment", response.Content.Headers.ContentDisposition?.ToString() ?? response.Headers.GetValues("Content-Disposition").First());
        var json = await response.Content.ReadAsStringAsync();
        Assert.DoesNotContain(hash, json);
        foreach (var tokenHash in tokenHashes)
        {
            Assert.DoesNotContain(tokenHash, json);
        }

        Assert.DoesNotContain(user.User.Id.ToString(), json);
        Assert.DoesNotContain("password", json, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("token", json, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("lastLogin", json, StringComparison.OrdinalIgnoreCase);

        using var document = JsonDocument.Parse(json);
        var root = document.RootElement;
        Assert.Equal("opentrpg-users", root.GetProperty("format").GetString());
        Assert.Equal(2, root.GetProperty("version").GetInt32());
        var exported = root.GetProperty("users").EnumerateArray().Single(u => u.GetProperty("email").GetString() == user.Email);
        Assert.Equal(
            ["displayName", "email", "isActive", "language", "notificationsEnabled", "role"],
            exported.EnumerateObject().Select(p => p.Name).Order(StringComparer.Ordinal).ToArray());
    }

    [Fact]
    public async Task Export_and_import_are_admin_only()
    {
        var user = await factory.CreateSignedInUserAsync();

        Assert.Equal(HttpStatusCode.Forbidden, (await user.Client.GetAsync(ExportUrl)).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await user.Client.PostAsync(ImportUrl + "?dryRun=true", JsonBody(UsersFile()))).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await factory.CreateClient().GetAsync(ExportUrl)).StatusCode);
    }

    [Fact]
    public async Task Export_can_be_limited_to_the_members_of_a_campaign()
    {
        var admin = await factory.CreateAdminClientAsync();
        var owner = await factory.CreateSignedInUserAsync("Dueña");
        var player = await factory.CreateSignedInUserAsync("Jugadora");
        var outsider = await factory.CreateSignedInUserAsync("Ajena");
        var campaign = await owner.CreateCampaignAsync();
        await owner.AddMemberAsync(campaign.Id, player, "Player");

        var export = (await admin.GetFromJsonAsync<UsersExportDto>($"{ExportUrl}?campaignId={campaign.Id}"))!;

        Assert.Equal(new[] { owner.Email, player.Email }.Order(StringComparer.Ordinal).ToArray(), export.Users.Select(u => u.Email).Order(StringComparer.Ordinal).ToArray());
        Assert.DoesNotContain(export.Users, u => u.Email == outsider.Email);
        Assert.Equal(HttpStatusCode.NotFound, (await admin.GetAsync($"{ExportUrl}?campaignId={Guid.NewGuid()}")).StatusCode);
    }

    [Fact]
    public async Task Dry_run_reports_and_writes_nothing()
    {
        var admin = await factory.CreateAdminClientAsync();
        var existing = await factory.CreateSignedInUserAsync();
        var newEmail = $"nueva-{Guid.NewGuid():N}@example.com";
        var before = await CountUsersAsync();
        var emailsBefore = factory.Emails.Messages.Count;

        var response = await admin.PostAsync(ImportUrl + "?dryRun=true", JsonBody(UsersFile(
            new { email = newEmail, displayName = "Nueva", role = "User", isActive = true, notificationsEnabled = true },
            new { email = existing.Email.ToUpperInvariant(), displayName = "Ya está", role = "User" },
            new { email = "no-es-un-correo", displayName = "Mal", role = "User" })));

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var report = (await response.Content.ReadFromJsonAsync<UserImportReportDto>())!;
        Assert.True(report.DryRun);
        Assert.Equal([newEmail], report.Create.Select(c => c.Email).ToArray());
        Assert.Equal([existing.Email], report.Skip.Select(s => s.Email).ToArray());
        var invalid = Assert.Single(report.Invalid);
        Assert.Equal(2, invalid.Index);
        Assert.Equal("The email address is not valid.", invalid.Reason);
        Assert.Equal(before, await CountUsersAsync());
        Assert.Equal(emailsBefore, factory.Emails.Messages.Count);
    }

    private static object UsersFile(params object[] users) => new { format = "opentrpg-users", version = OpenTrpg.Core.Application.Users.UserArchiveFormat.Version, exportedAt = DateTimeOffset.UtcNow, users };

    private static StringContent JsonBody(object value) => new(JsonSerializer.Serialize(value), Encoding.UTF8, "application/json");

    private async Task<int> CountUsersAsync()
    {
        var count = 0;
        await factory.WithDbAsync(async db => count = await db.Users.CountAsync());
        return count;
    }
}
