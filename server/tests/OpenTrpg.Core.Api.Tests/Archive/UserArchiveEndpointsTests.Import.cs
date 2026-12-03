using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Application.Users;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests.Archive;

public partial class UserArchiveEndpointsTests
{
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

            var untouched = await db.Users.SingleAsync(u => u.Id == existing.Id);
            Assert.Equal("Original", untouched.DisplayName);
            Assert.True(untouched.IsActive);
            Assert.Equal("User", untouched.Role.ToString());
        });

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

        var beforeOneZero = await admin.PostAsync(ImportUrl + "?dryRun=true", JsonBody(new { format = "opentrpg-users", version = 1, users = Array.Empty<object>() }));
        Assert.Equal(HttpStatusCode.BadRequest, beforeOneZero.StatusCode);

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
}
