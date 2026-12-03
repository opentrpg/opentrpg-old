using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Domain.Sessions;
using static OpenTrpg.Core.Api.Tests.Sessions.SessionTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Sessions;

public sealed partial class ReminderTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Fact]
    public async Task Creating_a_session_in_three_days_generates_the_two_default_reminders()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var startsAt = FromNow(TimeSpan.FromDays(3));

        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, startsAt: startsAt);

        var stored = await factory.RemindersOfAsync(session.Id);
        Assert.Equal([(1440, startsAt.AddHours(-24)), (120, startsAt.AddHours(-2))], stored.Select(r => (r.OffsetMinutes, r.SendAt)));
        Assert.All(stored, r => Assert.Equal((0, null, null), (r.Attempts, r.SentAt, r.FailedAt)));

        Assert.Equal([1440, 120], session.Reminders!.Select(r => r.OffsetMinutes));
        Assert.Equal(startsAt.AddHours(-24), session.Reminders![0].SendAt);
        Assert.Null((await scenario.Player.GetSessionAsync(session.Id)).Reminders);
    }

    [Fact]
    public async Task Only_offsets_whose_send_time_is_still_in_the_future_get_a_reminder()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var inThreeHours = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, startsAt: FromNow(TimeSpan.FromHours(3)));
        var inOneHour = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, startsAt: FromNow(TimeSpan.FromHours(1)));
        var past = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, startsAt: FromNow(TimeSpan.FromDays(-1)));

        Assert.Equal([120], (await factory.RemindersOfAsync(inThreeHours.Id)).Select(r => r.OffsetMinutes));
        Assert.Empty(await factory.RemindersOfAsync(inOneHour.Id));
        Assert.Empty(await factory.RemindersOfAsync(past.Id));
    }

    [Fact]
    public async Task Moving_the_date_regenerates_the_pending_reminders()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, startsAt: FromNow(TimeSpan.FromDays(3)));
        var oldIds = (await factory.RemindersOfAsync(session.Id)).Select(r => r.Id).ToHashSet();

        var newStart = FromNow(TimeSpan.FromDays(10));
        var moved = await scenario.Dm.PatchSessionAsync(session.Id, new { startsAt = newStart });

        var stored = await factory.RemindersOfAsync(session.Id);
        Assert.Equal([(1440, newStart.AddHours(-24)), (120, newStart.AddHours(-2))], stored.Select(r => (r.OffsetMinutes, r.SendAt)));
        Assert.DoesNotContain(stored, r => oldIds.Contains(r.Id));
        Assert.Equal(newStart.AddHours(-24), moved.Reminders![0].SendAt);

        await scenario.Dm.PatchSessionAsync(session.Id, new { title = "Otro título" });
        Assert.Equal(stored.Select(r => r.Id), (await factory.RemindersOfAsync(session.Id)).Select(r => r.Id));
    }

    [Fact]
    public async Task Cancelling_removes_the_pending_reminders_and_scheduling_again_restores_them()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId);

        var cancelled = await scenario.Dm.PatchSessionAsync(session.Id, new { status = "Cancelled" });
        Assert.Equal("Cancelled", cancelled.Status);
        Assert.Empty(cancelled.Reminders!);
        Assert.Empty(await factory.RemindersOfAsync(session.Id));

        await scenario.Dm.PatchSessionAsync(session.Id, new { startsAt = FromNow(TimeSpan.FromDays(8)) });
        Assert.Empty(await factory.RemindersOfAsync(session.Id));

        var restored = await scenario.Dm.PatchSessionAsync(session.Id, new { status = "Scheduled" });
        Assert.Equal(2, restored.Reminders!.Count);
        Assert.Equal(2, (await factory.RemindersOfAsync(session.Id)).Count);

        var done = await scenario.Dm.PatchSessionAsync(session.Id, new { status = "Done" });
        Assert.Empty(done.Reminders!);
    }

    [Fact]
    public async Task Changing_the_campaign_offsets_regenerates_the_reminders_of_upcoming_sessions()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var startsAt = FromNow(TimeSpan.FromDays(3));
        var upcoming = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, startsAt: startsAt);
        var past = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, startsAt: FromNow(TimeSpan.FromDays(-3)));

        var campaign = await scenario.Dm.PatchSettingsAsync(scenario.CampaignId, new { reminderOffsetsMinutes = new[] { 60, 2880 } });

        Assert.Equal([2880, 60], campaign.ReminderOffsetsMinutes);
        Assert.Equal(
            [(2880, startsAt.AddDays(-2)), (60, startsAt.AddHours(-1))],
            (await factory.RemindersOfAsync(upcoming.Id)).Select(r => (r.OffsetMinutes, r.SendAt)));
        Assert.Empty(await factory.RemindersOfAsync(past.Id));

        var another = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, startsAt: FromNow(TimeSpan.FromDays(9)));
        Assert.Equal([2880, 60], another.Reminders!.Select(r => r.OffsetMinutes));
        await scenario.Dm.PatchSettingsAsync(scenario.CampaignId, new { reminderOffsetsMinutes = Array.Empty<int>() });
        Assert.Empty(await factory.RemindersOfAsync(another.Id));
    }

    [Fact]
    public async Task Notify_emails_members_with_notifications_enabled_and_only_dms_can_send_it()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, "La mina perdida");
        var campaignName = (await scenario.Dm.Client.GetFromJsonAsync<OpenTrpg.Core.Application.Campaigns.CampaignDto>(scenario.Url))!.Name;
        await scenario.Player.SetNotificationsAsync(false);

        var response = await scenario.Dm.Client.PostAsJsonAsync($"/api/v1/sessions/{session.Id}/notify", new { subject = "Cambio de sitio", message = "Nos vemos en la biblioteca.\nTraed café." });

        Assert.Equal(HttpStatusCode.Accepted, response.StatusCode);
        Assert.Empty(factory.Emails.SentTo(scenario.Player.Email));
        foreach (var user in new[] { scenario.Owner, scenario.Dm })
        {
            var email = Assert.Single(factory.Emails.SentTo(user.Email));
            Assert.Equal($"[{campaignName}] Cambio de sitio", email.Subject);
            Assert.Contains("Nos vemos en la biblioteca.", email.TextBody);
            Assert.Contains("Traed café.", WebUtility.HtmlDecode(email.HtmlBody));
            Assert.Equal(session.Id, FakeEmailSender.ExtractSessionLink(email).SessionId);
        }

        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.PostAsJsonAsync($"/api/v1/sessions/{session.Id}/notify", new { subject = "a", message = "b" })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.PostAsJsonAsync($"/api/v1/sessions/{session.Id}/notify", new { subject = "a", message = "b" })).StatusCode);

        foreach (var body in new object[]
                 {
                     new { subject = "", message = "b" },
                     new { subject = "a", message = "" },
                     new { subject = "una\nlínea", message = "b" },
                     new { subject = new string('x', 151), message = "b" },
                 })
        {
            Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PostAsJsonAsync($"/api/v1/sessions/{session.Id}/notify", body)).StatusCode);
        }
    }

    [Fact]
    public async Task Notify_fails_when_no_email_could_be_delivered()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId);
        var emails = new[] { scenario.Owner.Email, scenario.Dm.Email, scenario.Player.Email };
        factory.Emails.FailWhen = m => emails.Contains(m.To) ? new InvalidOperationException("SMTP caído") : null;
        try
        {
            var response = await scenario.Dm.Client.PostAsJsonAsync($"/api/v1/sessions/{session.Id}/notify", new { subject = "a", message = "b" });
            Assert.Equal(HttpStatusCode.InternalServerError, response.StatusCode);
        }
        finally
        {
            factory.Emails.FailWhen = null;
        }
    }

    private static string SessionLocal(DateTimeOffset startsAt)
    {
        var local = TimeZoneInfo.ConvertTime(startsAt, TimeZoneInfo.FindSystemTimeZoneById("Europe/Madrid"));
        return local.ToString("dddd d MMMM yyyy, HH:mm", System.Globalization.CultureInfo.InvariantCulture);
    }
}
