using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Realtime;
using OpenTrpg.Core.Api.Tests.Content;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application;

namespace OpenTrpg.Core.Api.Tests.Realtime;

public sealed class EventSequenceTests(ReplayApiFactory factory) : IClassFixture<ReplayApiFactory>
{
    [Fact]
    public async Task Every_campaign_numbers_its_events_on_its_own()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateCampaignScenarioAsync();
        await StashAsync(s);
        await using var player = await HubEventRecorder.ConnectAsync(factory, s.Player);
        var start = await player.JoinAsync(s.CampaignId);
        await using var otherPlayer = await HubEventRecorder.ConnectAsync(factory, other.Player);
        var otherStart = await otherPlayer.JoinAsync(other.CampaignId);

        await StashAsync(s);
        await StashAsync(s);
        await StashAsync(other);

        var events = await player.WaitForAsync(2);
        Assert.Equal([(start + 1, (long?)start), (start + 2, start + 1)], events.Select(e => (e.Seq, e.Prev)));
        var otherEvent = Assert.Single(await otherPlayer.WaitForAsync(1));
        Assert.Equal((otherStart + 1, (long?)otherStart), (otherEvent.Seq, otherEvent.Prev));
    }

    [Fact]
    public async Task Joining_with_the_last_seq_replays_exactly_the_missed_events_in_order()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        long last;
        await using (var first = await HubEventRecorder.ConnectAsync(factory, s.Player))
        {
            last = await first.JoinAsync(s.CampaignId);
        }

        await StashAsync(s);
        await StashAsync(s);
        await StashAsync(s);
        await using var again = await HubEventRecorder.ConnectAsync(factory, s.Player);
        var current = await again.JoinAsync(s.CampaignId, last);

        var replayed = await again.WaitForAsync(3);
        Assert.Equal(last + 3, current);
        Assert.Equal([last + 1, last + 2, last + 3], replayed.Select(e => e.Seq));
        Assert.Equal([last, last + 1, last + 2], replayed.Select(e => e.Prev ?? 0));
        Assert.All(replayed, e => Assert.Equal(CampaignEventTypes.PartyStashUpdated, e.Type));
    }

    [Fact]
    public async Task A_fresh_join_replays_nothing()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        await StashAsync(s);
        await using var player = await HubEventRecorder.ConnectAsync(factory, s.Player);
        await player.JoinAsync(s.CampaignId);
        await StashAsync(s);

        var events = await player.WaitForAsync(1);
        await Task.Delay(300);
        Assert.Single(player.Events);
        Assert.Equal(CampaignEventTypes.PartyStashUpdated, events[0].Type);
    }

    [Fact]
    public async Task The_replay_only_carries_what_each_member_would_have_received_live()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId);
        long last;
        await using (var first = await HubEventRecorder.ConnectAsync(factory, s.Player))
        {
            last = await first.JoinAsync(s.CampaignId);
        }

        Assert.Equal(HttpStatusCode.NoContent, (await s.Player.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/activity", new { characterId = hero.Id, kind = "roll", title = "Ataque", detail = "12" })).StatusCode);
        await s.Dm.CreateMapAsync(s.CampaignId, "Guarida", "DmOnly");
        Assert.Equal(HttpStatusCode.Created, (await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/messages", new { characterIds = new[] { hero.Id }, body = "Psst." })).StatusCode);
        await StashAsync(s);

        await using var player = await HubEventRecorder.ConnectAsync(factory, s.Player);
        await player.JoinAsync(s.CampaignId, last);
        await using var dm = await HubEventRecorder.ConnectAsync(factory, s.Dm);
        await dm.JoinAsync(s.CampaignId, last);

        var playerEvents = await player.WaitForAsync(2);
        var dmEvents = await dm.WaitForAsync(3);
        await Task.Delay(300);
        Assert.Equal([CampaignEventTypes.MessageReceived, CampaignEventTypes.PartyStashUpdated], player.Events.Select(e => e.Type));
        Assert.Equal(last, playerEvents[0].Prev);
        Assert.Equal(playerEvents[0].Seq, playerEvents[1].Prev);
        Assert.Equal([CampaignEventTypes.ActivityLogged, CampaignEventTypes.MapUpdated, CampaignEventTypes.PartyStashUpdated], dm.Events.Select(e => e.Type));
        Assert.Equal(dmEvents[2].Seq, playerEvents[1].Seq);
    }

    [Fact]
    public async Task A_last_seq_older_than_the_ring_or_from_before_a_restart_gets_a_gap()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        long last;
        await using (var first = await HubEventRecorder.ConnectAsync(factory, s.Player))
        {
            last = await first.JoinAsync(s.CampaignId);
        }

        for (var i = 0; i <= ReplayApiFactory.ReplayEvents; i++)
        {
            await StashAsync(s);
        }

        await using var late = await HubEventRecorder.ConnectAsync(factory, s.Player);
        var current = await late.JoinAsync(s.CampaignId, last);
        await using var restarted = await HubEventRecorder.ConnectAsync(factory, s.Dm);
        await restarted.JoinAsync(s.CampaignId, 1);

        var gap = Assert.Single(await late.WaitForAsync(1));
        await Task.Delay(300);
        Assert.Single(late.Events);
        Assert.Equal((HubEvent.SyncGap, current, (long?)null), (gap.Type, gap.Seq, gap.Prev));
        Assert.Equal(HubEvent.SyncGap, Assert.Single(await restarted.WaitForAsync(1)).Type);
    }

    [Fact]
    public async Task A_granted_level_reaches_each_connection_of_the_owner_once()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        await using var joined = await HubEventRecorder.ConnectAsync(factory, s.Player);
        await joined.JoinAsync(s.CampaignId);
        await using var elsewhere = await HubEventRecorder.ConnectAsync(factory, s.Player);

        var response = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { hero.Id } });
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);

        static bool Granted(HubEvent e) => e.Type == Dnd5eEventTypes.LevelUpGranted;
        var live = Assert.Single(await joined.WaitForAsync(Granted, 1));
        var plain = Assert.Single(await elsewhere.WaitForAsync(Granted, 1));
        await Task.Delay(300);
        Assert.Single(joined.Events, Granted);
        Assert.Single(elsewhere.Events, Granted);
        Assert.Equal((hero.Id, live.Seq), (plain.CharacterId!.Value, plain.Seq));
        Assert.NotNull(live.Prev);
        Assert.Null(plain.Prev);
    }

    private static async Task StashAsync(CampaignScenario s) =>
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/stash/money", new { delta = 5 })).StatusCode);
}
