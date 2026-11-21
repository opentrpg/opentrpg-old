using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Application.Users;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests.Archive;

/// <summary>Phase 39A: export and import of the users of an instance (admin only, never with passwords or tokens).</summary>
public class UserArchiveEndpointsTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    private const string ExportUrl = "/api/v1/admin/users/export";
    private const string ImportUrl = "/api/v1/admin/users/import";

    [Fact]
    public async Task Export_never_contains_password_hashes_tokens_last_login_or_ids()
    {
        var admin = await factory.CreateAdminClientAsync();
        // A user with a password, a refresh token (it logged in) and a used setup token.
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
        Assert.Equal(1, root.GetProperty("version").GetInt32());
        var exported = root.GetProperty("users").EnumerateArray().Single(u => u.GetProperty("email").GetString() == user.Email);
        Assert.Equal(
            ["displayName", "email", "isActive", "notificationsEnabled", "role"],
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
        Assert.Equal("El correo electrónico no es válido.", invalid.Reason);
        Assert.Equal(before, await CountUsersAsync());
        Assert.Equal(emailsBefore, factory.Emails.Messages.Count);
    }

    [Fact]
    public async Task Import_creates_new_users_without_password_skips_existing_and_repeated_emails_and_sends_setup_emails()
    {
        var admin = await factory.CreateAdminClientAsync();
        var existing = await factory.CreateSignedInUserAsync("Original");
        var first = $"Primera-{Guid.NewGuid():N}@Example.com";
        var second = $"segunda-{Guid.NewGuid():N}@example.com";

        var response = await admin.PostAsync(ImportUrl, JsonBody(UsersFile(
            new { email = first, displayName = " Primera ", role = "Admin", isActive = true, notificationsEnabled = false },
            new { email = first.ToLowerInvariant(), displayName = "Repetida", role = "User" },
            new { email = second, displayName = "Segunda", role = "User", isActive = false },
            new { email = existing.Email, displayName = "Cambiado", role = "Admin", isActive = false },
            new { email = "x@example.com", displayName = "", role = "User" },
            new { email = "y@example.com", displayName = "Rol raro", role = "Root" })));

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var report = (await response.Content.ReadFromJsonAsync<UserImportReportDto>())!;
        Assert.False(report.DryRun);
        Assert.Equal([first.ToLowerInvariant(), second], report.Create.Select(c => c.Email).ToArray());
        Assert.Equal(2, report.Skip.Count);
        Assert.Equal(2, report.Invalid.Count);
        Assert.Equal(1, report.EmailsSent);

        await factory.WithDbAsync(async db =>
        {
            var created = await db.Users.SingleAsync(u => u.Email == first.ToLowerInvariant());
            Assert.Null(created.PasswordHash);
            Assert.Equal("Primera", created.DisplayName);
            Assert.Equal("Admin", created.Role.ToString());
            Assert.False(created.NotificationsEnabled);
            Assert.False((await db.Users.SingleAsync(u => u.Email == second)).IsActive);

            // The existing account is untouched.
            var untouched = await db.Users.SingleAsync(u => u.Id == existing.Id);
            Assert.Equal("Original", untouched.DisplayName);
            Assert.True(untouched.IsActive);
            Assert.Equal("User", untouched.Role.ToString());
        });

        // The setup email of the active user works; the deactivated one gets none.
        var token = factory.Emails.LastTokenSentTo(first.ToLowerInvariant());
        var set = await factory.CreateClient().PostAsJsonAsync("/api/v1/auth/password/set", new { token, password = "una-contraseña-buena" });
        Assert.Equal(HttpStatusCode.NoContent, set.StatusCode);
        Assert.Empty(factory.Emails.SentTo(second));
    }

    [Fact]
    public async Task Import_without_emails_creates_the_users_and_sends_nothing()
    {
        var admin = await factory.CreateAdminClientAsync();
        var email = $"silenciosa-{Guid.NewGuid():N}@example.com";

        var report = (await (await admin.PostAsync(ImportUrl + "?sendEmails=false", JsonBody(UsersFile(new { email, displayName = "Silenciosa", role = "User" }))))
            .Content.ReadFromJsonAsync<UserImportReportDto>())!;

        Assert.Single(report.Create);
        Assert.Equal(0, report.EmailsSent);
        Assert.Empty(factory.Emails.SentTo(email));
        // The admin can send it later with the existing endpoint.
        Guid id = Guid.Empty;
        await factory.WithDbAsync(async db => id = (await db.Users.SingleAsync(u => u.Email == email)).Id);
        Assert.Equal(HttpStatusCode.Accepted, (await admin.PostAsync($"/api/v1/admin/users/{id}/setup-email", null)).StatusCode);
        Assert.Single(factory.Emails.SentTo(email));
    }

    [Fact]
    public async Task Import_keeps_the_users_when_smtp_fails()
    {
        var admin = await factory.CreateAdminClientAsync();
        var email = $"sin-smtp-{Guid.NewGuid():N}@example.com";
        factory.Emails.FailWhen = m => m.To == email ? new IOException("SMTP caído") : null;
        try
        {
            var report = (await (await admin.PostAsync(ImportUrl, JsonBody(UsersFile(new { email, displayName = "Sin SMTP", role = "User" }))))
                .Content.ReadFromJsonAsync<UserImportReportDto>())!;

            Assert.Equal(1, report.EmailsFailed);
            await factory.WithDbAsync(async db => Assert.True(await db.Users.AnyAsync(u => u.Email == email)));
        }
        finally
        {
            factory.Emails.FailWhen = null;
        }
    }

    [Fact]
    public async Task Import_rejects_files_of_another_format_or_version_or_too_many_users()
    {
        var admin = await factory.CreateAdminClientAsync();

        var wrongFormat = await admin.PostAsync(ImportUrl + "?dryRun=true", JsonBody(new { format = "otra-cosa", version = 1, users = Array.Empty<object>() }));
        Assert.Equal(HttpStatusCode.BadRequest, wrongFormat.StatusCode);

        var noVersion = await admin.PostAsync(ImportUrl + "?dryRun=true", JsonBody(new { format = "opentrpg-users", users = Array.Empty<object>() }));
        Assert.Equal(HttpStatusCode.BadRequest, noVersion.StatusCode);

        var notJson = await admin.PostAsync(ImportUrl + "?dryRun=true", new StringContent("{ no es json", Encoding.UTF8, "application/json"));
        Assert.Equal(HttpStatusCode.BadRequest, notJson.StatusCode);

        var many = Enumerable.Range(0, UserArchiveFormat.MaxUsers + 1).Select(i => new { email = $"u{i}@example.com", displayName = "U", role = "User" }).ToArray();
        var tooMany = await admin.PostAsync(ImportUrl + "?dryRun=true", JsonBody(UsersFile(many)));
        Assert.Equal(HttpStatusCode.BadRequest, tooMany.StatusCode);
    }

    [Fact]
    public async Task Import_rejects_files_larger_than_5_mb()
    {
        var admin = await factory.CreateAdminClientAsync();
        var padding = new string('a', (int)UserArchiveFormat.MaxBytes);
        var content = new StringContent($"{{\"format\":\"opentrpg-users\",\"version\":1,\"users\":[],\"pad\":\"{padding}\"}}", Encoding.UTF8, "application/json");

        var response = await admin.PostAsync(ImportUrl + "?dryRun=true", content);

        Assert.Equal(HttpStatusCode.RequestEntityTooLarge, response.StatusCode);
    }

    [Fact]
    public async Task Import_accepts_the_file_as_multipart_and_logs_no_personal_data()
    {
        var admin = await factory.CreateAdminClientAsync();
        var email = $"multipart-{Guid.NewGuid():N}@example.com";
        using var form = new MultipartFormDataContent();
        var file = new ByteArrayContent(JsonSerializer.SerializeToUtf8Bytes(UsersFile(new { email, displayName = "Por formulario", role = "User" })));
        file.Headers.ContentType = new MediaTypeHeaderValue("application/json");
        form.Add(file, "file", "usuarios.json");

        var response = await admin.PostAsync(ImportUrl + "?sendEmails=false", form);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Single((await response.Content.ReadFromJsonAsync<UserImportReportDto>())!.Create);
        await admin.GetAsync(ExportUrl);
        Assert.DoesNotContain(factory.Logs.Entries, e => e.Message.Contains(email, StringComparison.OrdinalIgnoreCase));
        Assert.Contains(factory.Logs.Entries, e => e.Message.Contains("exported", StringComparison.Ordinal) && e.Message.Contains("users", StringComparison.Ordinal));
    }

    private static object UsersFile(params object[] users) => new { format = "opentrpg-users", version = 1, exportedAt = DateTimeOffset.UtcNow, users };

    private static StringContent JsonBody(object value) => new(JsonSerializer.Serialize(value), Encoding.UTF8, "application/json");

    private async Task<int> CountUsersAsync()
    {
        var count = 0;
        await factory.WithDbAsync(async db => count = await db.Users.CountAsync());
        return count;
    }
}
