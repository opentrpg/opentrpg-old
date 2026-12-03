using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Sessions;
using OpenTrpg.Core.Domain.Sessions;
using Microsoft.EntityFrameworkCore;
using static OpenTrpg.Core.Api.Tests.Sessions.SessionTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Sessions;

public sealed partial class SessionEndpointsTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Fact]
    public async Task A_dm_creates_a_session_and_gets_the_dto()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var startsAt = FromNow(TimeSpan.FromDays(3));

        var response = await scenario.Dm.PostSessionAsync(scenario.CampaignId, "  La mina perdida ", startsAt, 180, "Taberna del Dragón", "Traed dados");

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var session = (await response.Content.ReadFromJsonAsync<SessionDto>())!;
        Assert.Equal($"/api/v1/sessions/{session.Id}", response.Headers.Location?.OriginalString);
        Assert.Equal((1, scenario.CampaignId, "La mina perdida"), (session.Number, session.CampaignId, session.Title));
        Assert.Equal(startsAt, session.StartsAt);
        Assert.Equal((180, "Taberna del Dragón", "Traed dados", "Scheduled"), (session.DurationMinutes, session.Location, session.Notes, session.Status));
        Assert.Null(session.SummaryMarkdown);
        Assert.Null(session.MyRsvp);
        Assert.Empty(session.Rsvps);
        Assert.Equal(new RsvpCountsDto(0, 0, 0, 3), session.Counts);

        Assert.Equal(2, (await scenario.Owner.CreateSessionAsync(scenario.CampaignId)).Number);
    }

    [Fact]
    public async Task Players_and_outsiders_cannot_create_edit_or_delete_sessions()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId);
        var url = $"/api/v1/sessions/{session.Id}";

        var startsAt = FromNow(TimeSpan.FromDays(2));
        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.PostSessionAsync(scenario.CampaignId, "Nueva", startsAt)).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.PatchAsJsonAsync(url, new { title = "x" })).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.DeleteAsync(url)).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.PostAsJsonAsync($"{url}/notify", new { subject = "a", message = "b" })).StatusCode);

        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.PostSessionAsync(scenario.CampaignId, "Nueva", startsAt)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.GetAsync(url)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.PatchAsJsonAsync(url, new { title = "x" })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.GetAsync($"{scenario.Url}/sessions")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.RespondRawAsync(session.Id, "Yes")).StatusCode);

        Assert.Equal(HttpStatusCode.Unauthorized, (await factory.CreateClient().GetAsync(url)).StatusCode);
        Assert.Equal("La mina perdida", (await scenario.Dm.GetSessionAsync(session.Id)).Title);
    }

    [Fact]
    public async Task Number_is_correlative_per_campaign_and_stable_when_dates_change()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateCampaignScenarioAsync();

        var late = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, "Tarde", FromNow(TimeSpan.FromDays(30)));
        var early = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, "Temprano", FromNow(TimeSpan.FromDays(5)));
        var third = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, "Tercera", FromNow(TimeSpan.FromDays(10)));
        var otherFirst = await other.Dm.CreateSessionAsync(other.CampaignId);

        Assert.Equal([1, 2, 3], [late.Number, early.Number, third.Number]);
        Assert.Equal(1, otherFirst.Number);

        var moved = await scenario.Dm.PatchSessionAsync(late.Id, new { startsAt = FromNow(TimeSpan.FromDays(60)) });
        Assert.Equal(1, moved.Number);
        var list = await scenario.Dm.Client.GetFromJsonAsync<List<SessionDto>>($"{scenario.Url}/sessions");
        Assert.Equal([2, 3, 1], list!.Select(s => s.Number));
    }

    [Fact]
    public async Task The_same_number_cannot_be_stored_twice_in_a_campaign()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var first = await scenario.Dm.CreateSessionAsync(scenario.CampaignId);

        var duplicate = GameSession.Create(scenario.CampaignId, first.Number, "Duplicada", DateTimeOffset.UtcNow, null, null, null, scenario.Dm.Id, DateTimeOffset.UtcNow);
        await Assert.ThrowsAsync<DbUpdateException>(() => factory.WithDbAsync(async db =>
        {
            db.GameSessions.Add(duplicate);
            await db.SaveChangesAsync();
        }));
    }

    [Fact]
    public async Task StartsAtLocal_uses_the_time_zone_of_the_campaign()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var summer = new DateTimeOffset(2026, 10, 10, 18, 0, 0, TimeSpan.Zero);
        var winter = new DateTimeOffset(2027, 1, 15, 18, 0, 0, TimeSpan.Zero);

        var inSummer = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, "Verano", summer);
        var inWinter = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, "Invierno", winter);

        Assert.Equal("Europe/Madrid", inSummer.TimeZoneId);
        Assert.Equal("2026-10-10T20:00:00+02:00", inSummer.StartsAtLocal);
        Assert.Equal("2027-01-15T19:00:00+01:00", inWinter.StartsAtLocal);
        Assert.Equal(summer, inSummer.StartsAt);

        var withOffset = await scenario.Dm.PostSessionAsync(scenario.CampaignId, "Con offset", new DateTimeOffset(2026, 10, 10, 20, 0, 0, TimeSpan.FromHours(2)));
        Assert.Equal(summer, (await withOffset.Content.ReadFromJsonAsync<SessionDto>())!.StartsAt);

        await scenario.Dm.PatchSettingsAsync(scenario.CampaignId, new { timeZoneId = "America/New_York" });
        var inNewYork = await scenario.Player.GetSessionAsync(inSummer.Id);
        Assert.Equal("America/New_York", inNewYork.TimeZoneId);
        Assert.Equal("2026-10-10T14:00:00-04:00", inNewYork.StartsAtLocal);
    }

    [Fact]
    public async Task Create_validates_the_body()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var url = $"{scenario.Url}/sessions";
        var startsAt = FromNow(TimeSpan.FromDays(1));

        foreach (var body in new object[]
                 {
                     new { title = "", startsAt },
                     new { title = "   ", startsAt },
                     new { title = new string('x', 201), startsAt },
                     new { title = "T" },
                     new { title = "T", startsAt, durationMinutes = 0 },
                     new { title = "T", startsAt, durationMinutes = 24 * 60 + 1 },
                     new { title = "T", startsAt, location = new string('x', 201) },
                     new { title = "T", startsAt, notes = new string('x', 10_001) },
                 })
        {
            var response = await scenario.Dm.Client.PostAsJsonAsync(url, body);
            Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        }
    }
}
