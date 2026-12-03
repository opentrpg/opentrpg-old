using System.Net;
using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Api.Tests.Sessions;

namespace OpenTrpg.Core.Api.Tests.Localization;

public sealed class LanguagePreferenceTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Theory]
    [InlineData("/admin", null, "lang=\"en\"", "Create administrator")]
    [InlineData("/admin", "es-AR,es;q=0.9", "lang=\"es\"", "Crear administrador")]
    [InlineData("/set-password?token=abc", "es", "lang=\"es\"", "Establecer contraseña")]
    [InlineData("/set-password?token=abc", "fr", "lang=\"en\"", "Set password")]
    public async Task Pages_follow_the_browser_language(string path, string? acceptLanguage, string lang, string title)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, path);
        if (acceptLanguage is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", acceptLanguage);
        }

        var response = await factory.CreateClient().SendAsync(request);
        var html = await response.Content.ReadAsStringAsync();

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Contains(lang, html);
        Assert.Contains($"<title>{System.Text.Encodings.Web.HtmlEncoder.Default.Encode(title)} · OpenTRPG</title>", html);
        Assert.DoesNotContain("{{", html);
        Assert.DoesNotContain("/*texts*/", html);
    }

    [Fact]
    public async Task Login_stores_the_request_language_and_keeps_it_without_one()
    {
        var user = await factory.CreateUserAsync();

        await LoginAsync(user, "es-ES");
        Assert.Equal("es", await PreferredLanguageAsync(user));

        await LoginAsync(user, null);
        Assert.Equal("es", await PreferredLanguageAsync(user));

        await LoginAsync(user, "en");
        Assert.Equal("en", await PreferredLanguageAsync(user));
    }

    [Fact]
    public async Task Mails_use_the_preferred_language_of_the_recipient()
    {
        var user = await factory.CreateUserAsync();
        await LoginAsync(user, "es");

        var response = await factory.CreateClient().PostAsJsonAsync("/api/v1/auth/password/forgot", new { email = user.Email });

        Assert.True(response.IsSuccessStatusCode);
        Assert.Equal("Restablecer contraseña", factory.Emails.LastSentTo(user.Email).Subject);
    }

    [Fact]
    public async Task Reminders_outside_a_request_use_the_recipient_language_or_english()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        await factory.WithDbAsync(async db =>
        {
            (await db.Users.SingleAsync(u => u.Id == scenario.Player.Id)).SetPreferredLanguage("es");
            await db.SaveChangesAsync();
        });
        var startsAt = new DateTimeOffset(DateTime.UtcNow.Date.AddDays(3).AddHours(18), TimeSpan.Zero);
        await scenario.Dm.CreateSessionAsync(scenario.CampaignId, "Faro", startsAt);

        await factory.ProcessRemindersAsync(startsAt.AddHours(-24).AddMinutes(1));

        Assert.StartsWith("Recordatorio: Faro", factory.Emails.LastSentTo(scenario.Player.Email).Subject);
        Assert.StartsWith("Reminder: Faro", factory.Emails.LastSentTo(scenario.Dm.Email).Subject);
    }

    private async Task LoginAsync(TestUser user, string? acceptLanguage)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/v1/auth/login")
        {
            Content = JsonContent.Create(new { email = user.Email, password = user.Password }),
        };
        if (acceptLanguage is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", acceptLanguage);
        }

        Assert.Equal(HttpStatusCode.OK, (await factory.CreateClient().SendAsync(request)).StatusCode);
    }

    private async Task<string?> PreferredLanguageAsync(TestUser user)
    {
        string? language = null;
        await factory.WithDbAsync(async db =>
            language = (await db.Users.SingleAsync(u => u.Id == user.User.Id)).PreferredLanguage);
        return language;
    }
}
