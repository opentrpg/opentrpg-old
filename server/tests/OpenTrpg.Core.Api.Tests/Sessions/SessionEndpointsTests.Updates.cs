using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Sessions;
using Microsoft.EntityFrameworkCore;
using static OpenTrpg.Core.Api.Tests.Sessions.SessionTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Sessions;

public sealed partial class SessionEndpointsTests
{
    [Fact]
    public async Task Patch_changes_only_the_given_fields_and_null_clears_the_optional_ones()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, "Original", durationMinutes: 120, location: "Taberna", notes: "Notas");

        var renamed = await scenario.Dm.PatchSessionAsync(session.Id, new { title = "Nuevo título" });
        Assert.Equal(("Nuevo título", 120, "Taberna", "Notas"), (renamed.Title, renamed.DurationMinutes, renamed.Location, renamed.Notes));

        var cleared = await scenario.Dm.PatchSessionAsync(session.Id, new { location = (string?)null, durationMinutes = (int?)null });
        Assert.Null(cleared.Location);
        Assert.Null(cleared.DurationMinutes);
        Assert.Equal("Notas", cleared.Notes);
        Assert.Equal(session.StartsAt, cleared.StartsAt);

        foreach (var body in new object[]
                 {
                     new { title = "" },
                     new { status = "Postponed" },
                     new { durationMinutes = 0 },
                     new { startsAt = default(DateTimeOffset) },
                 })
        {
            Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PatchAsJsonAsync($"/api/v1/sessions/{session.Id}", body)).StatusCode);
        }
    }

    [Fact]
    public async Task Rsvp_updates_the_answer_counts_and_comment()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId);

        var asPlayer = await scenario.Player.RespondAsync(session.Id, "Yes", "  Llevo yo la comida ");
        Assert.Equal("Yes", asPlayer.MyRsvp);
        Assert.Equal(new RsvpCountsDto(1, 0, 0, 2), asPlayer.Counts);

        await scenario.Dm.RespondAsync(session.Id, "Maybe");
        var changed = await scenario.Player.RespondAsync(session.Id, "No");
        Assert.Equal("No", changed.MyRsvp);
        Assert.Equal(new RsvpCountsDto(0, 1, 1, 1), changed.Counts);

        var seenByOwner = await scenario.Owner.GetSessionAsync(session.Id);
        Assert.Null(seenByOwner.MyRsvp);
        Assert.Equal(
            [("Dm User", "Maybe"), ("Player User", "No")],
            seenByOwner.Rsvps.Select(r => (r.DisplayName, r.Status)));
        Assert.NotNull(seenByOwner.Reminders);
        Assert.Null((await scenario.Player.GetSessionAsync(session.Id)).Reminders);

        Assert.Null(changed.Rsvps.Single(r => r.UserId == scenario.Player.Id).Comment);
        var commented = await scenario.Player.RespondAsync(session.Id, "Yes", "Llego tarde");
        Assert.Equal("Llego tarde", commented.Rsvps.Single(r => r.UserId == scenario.Player.Id).Comment);

        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Player.RespondRawAsync(session.Id, "Perhaps")).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Player.RespondRawAsync(session.Id, "Yes", new string('x', 501))).StatusCode);
    }

    [Fact]
    public async Task Rsvp_is_rejected_on_cancelled_sessions_and_ignores_members_who_left()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId);
        await scenario.Player.RespondAsync(session.Id, "Yes");

        await scenario.Owner.Client.DeleteAsync($"{scenario.Url}/members/{scenario.Player.Id}");
        var afterLeaving = await scenario.Dm.GetSessionAsync(session.Id);
        Assert.Empty(afterLeaving.Rsvps);
        Assert.Equal(new RsvpCountsDto(0, 0, 0, 2), afterLeaving.Counts);

        await scenario.Dm.PatchSessionAsync(session.Id, new { status = "Cancelled" });
        Assert.Equal(HttpStatusCode.Conflict, (await scenario.Dm.RespondRawAsync(session.Id, "Yes")).StatusCode);
    }

    [Fact]
    public async Task List_returns_upcoming_sessions_by_date_and_honors_includePast_from_and_to()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var past = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, "Pasada", FromNow(TimeSpan.FromDays(-10)));
        var soon = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, "Pronto", FromNow(TimeSpan.FromDays(2)));
        var later = await scenario.Dm.CreateSessionAsync(scenario.CampaignId, "Después", FromNow(TimeSpan.FromDays(20)));
        var url = $"{scenario.Url}/sessions";

        async Task<List<Guid>> Ids(string query) =>
            (await scenario.Player.Client.GetFromJsonAsync<List<SessionDto>>($"{url}{query}"))!.Select(s => s.Id).ToList();

        Assert.Equal([soon.Id, later.Id], await Ids(""));
        Assert.Equal([soon.Id, later.Id], await Ids("?includePast=false"));
        Assert.Equal([past.Id, soon.Id, later.Id], await Ids("?includePast=true"));
        Assert.Equal([past.Id, soon.Id], await Ids($"?from={Query(FromNow(TimeSpan.FromDays(-30)))}&to={Query(FromNow(TimeSpan.FromDays(10)))}"));
        Assert.Equal([soon.Id, later.Id], await Ids($"?from={Query(FromNow(TimeSpan.FromDays(1)))}"));
        Assert.Equal(
            HttpStatusCode.BadRequest,
            (await scenario.Player.Client.GetAsync($"{url}?from={Query(FromNow(TimeSpan.FromDays(5)))}&to={Query(FromNow(TimeSpan.FromDays(1)))}")).StatusCode);
    }

    [Fact]
    public async Task Delete_removes_the_session_with_its_answers_and_reminders()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId);
        await scenario.Player.RespondAsync(session.Id, "Yes");
        Assert.Equal(2, (await factory.RemindersOfAsync(session.Id)).Count);

        Assert.Equal(HttpStatusCode.NoContent, (await scenario.Dm.Client.DeleteAsync($"/api/v1/sessions/{session.Id}")).StatusCode);

        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Dm.Client.GetAsync($"/api/v1/sessions/{session.Id}")).StatusCode);
        Assert.Empty(await factory.RemindersOfAsync(session.Id));
        await factory.WithDbAsync(async db => Assert.False(await db.SessionRsvps.AnyAsync(r => r.SessionId == session.Id)));
    }

    [Fact]
    public async Task Me_sessions_lists_upcoming_scheduled_sessions_of_my_campaigns_only()
    {
        var owner = await factory.CreateSignedInUserAsync("Owner User");
        var member = await factory.CreateSignedInUserAsync("Member User");
        var first = await owner.CreateCampaignAsync("Primera");
        await owner.AddMemberAsync(first.Id, member, "Player");
        var second = await member.CreateCampaignAsync("Segunda");
        var foreignOwner = await factory.CreateSignedInUserAsync();
        var foreignCampaign = await foreignOwner.CreateCampaignAsync("Otra ajena");

        var inFirst = await owner.CreateSessionAsync(first.Id, "En la primera", FromNow(TimeSpan.FromDays(4)));
        var inSecond = await member.CreateSessionAsync(second.Id, "En la segunda", FromNow(TimeSpan.FromDays(2)));
        await owner.CreateSessionAsync(first.Id, "Pasada", FromNow(TimeSpan.FromDays(-3)));
        var cancelled = await owner.CreateSessionAsync(first.Id, "Cancelada", FromNow(TimeSpan.FromDays(6)));
        await owner.PatchSessionAsync(cancelled.Id, new { status = "Cancelled" });
        await foreignOwner.CreateSessionAsync(foreignCampaign.Id, "De otra campaña", FromNow(TimeSpan.FromDays(1)));

        var mine = await member.Client.GetFromJsonAsync<List<SessionDto>>("/api/v1/me/sessions");

        Assert.Equal([inSecond.Id, inFirst.Id], mine!.Select(s => s.Id));
        Assert.Equal(["Segunda", "Primera"], mine!.Select(s => s.CampaignName));
        Assert.DoesNotContain(mine!, s => s.Title == "De otra campaña");

        var ranged = await member.Client.GetFromJsonAsync<List<SessionDto>>(
            $"/api/v1/me/sessions?from={Query(FromNow(TimeSpan.FromDays(3)))}&to={Query(FromNow(TimeSpan.FromDays(5)))}");
        Assert.Equal([inFirst.Id], ranged!.Select(s => s.Id));

        var stranger = await factory.CreateSignedInUserAsync();
        Assert.Empty((await stranger.Client.GetFromJsonAsync<List<SessionDto>>("/api/v1/me/sessions"))!);
        Assert.Equal(HttpStatusCode.Unauthorized, (await factory.CreateClient().GetAsync("/api/v1/me/sessions")).StatusCode);
    }
}
