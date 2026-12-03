using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Api.Realtime;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Api.Tests.Realtime;
using OpenTrpg.Core.Api.Tests.Schema;
using OpenTrpg.Core.Application.Abstractions;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

[Trait("Category", "Postgres")]
public sealed class PostgresDeltaSessionTests
{
    private const string Outdated = "outdated";

    [PostgresFact]
    public async Task Tracking_deltas_on_postgres_match_fresh_reads_and_the_stored_update_time()
    {
        var connection = await PostgresDatabase.CreateAsync();
        try
        {
            await using var factory = new MeasurementApiFactory { PostgresConnection = connection };
            await PlayAsync(factory);
        }
        finally
        {
            await PostgresDatabase.DropAsync(connection);
        }
    }

    private static async Task PlayAsync(MeasurementApiFactory factory)
    {
        await using var t = await MeasurementTable.CreateAsync(factory, MeasurementMode.Delta, playerCount: 2);
        await using var recorder = await HubEventRecorder.ConnectAsync(factory, t.Scenario.Dm);
        await recorder.JoinAsync(t.Scenario.CampaignId);
        t.Ledger.Clock.Segment = MeasurementSegments.Session;
        var (first, second) = (t.Heroes[0].Id, t.Heroes[1].Id);
        var secondWind = t.Heroes[0].Resources.Single(r => r.Key == "second-wind").Id;
        var dm = t.Scenario.Dm.Client;

        await TrackAsync(t, recorder, factory, first, SessionScript.HitPoints, () => t.Players[0].Client.PatchAsJsonAsync($"{Sheet(first)}/combat", new { hitPointsCurrent = 15 }));
        await TrackAsync(t, recorder, factory, second, SessionScript.HitPoints, () => t.Players[1].Client.PatchAsJsonAsync($"{Sheet(second)}/combat", new { hitPointsCurrent = 13 }));
        await TrackAsync(t, recorder, factory, first, SessionScript.HitPoints, () => dm.PostAsJsonAsync($"{Party(t)}/adjust", new[] { new { characterId = first, hitPointsDelta = -4, temporaryHitPoints = 3 } }));
        await TrackAsync(t, recorder, factory, second, SessionScript.HitPoints, () => t.Players[1].Client.PatchAsJsonAsync($"{Sheet(second)}/combat", new { temporaryHitPoints = 5 }));
        await TrackAsync(t, recorder, factory, first, SessionScript.ResourceUse, () => t.Players[0].Client.PostAsync($"{Sheet(first)}/resources/{secondWind}/spend", null));
        await TrackAsync(t, recorder, factory, first, SessionScript.ResourceUse, () => dm.PostAsync($"{Sheet(first)}/resources/{secondWind}/restore", null));

        var updates = recorder.Events.Count(IsUpdate);
        await t.ActAsync(SessionScript.Condition, () => dm.PatchAsJsonAsync($"{Sheet(second)}/combat", new { conditions = new[] { new { index = "prone" } } }));
        var condition = (await recorder.WaitForAsync(IsUpdate, updates + 1)).Last();
        Assert.Equal(second, condition.CharacterId);
        Assert.Null(condition.Delta);

        t.PlayerClients[0].Outdate(first);
        t.Dm.Outdate(first);
        await TrackAsync(t, recorder, factory, first, Outdated, () => dm.PostAsJsonAsync($"{Party(t)}/adjust", new[] { new { characterId = first, hitPointsDelta = 2 } }));

        var requests = t.Ledger.Http.Where(r => r.Segment == MeasurementSegments.Session).ToList();
        Assert.DoesNotContain(requests, r => r.Action is SessionScript.HitPoints or SessionScript.ResourceUse);
        Assert.Contains(requests, r => r.Action == SessionScript.Condition);
        Assert.Contains(requests, r => r.Action == Outdated && r.Client == "dm" && r.Path == Party(t));
        Assert.Contains(requests, r => r.Action == Outdated && r.Client == "player1" && r.Path == ItemTestHelpers.CharacterUrl(first));
        foreach (var client in t.Clients)
        {
            Assert.Empty(await client.DivergentAsync());
        }
    }

    private static async Task TrackAsync(MeasurementTable t, HubEventRecorder recorder, MeasurementApiFactory factory, Guid hero, string action, Func<Task<HttpResponseMessage>> act)
    {
        var before = recorder.Events.Count(e => e.Delta is not null);
        await t.ActAsync(action, async () => (await act()).EnsureSuccessStatusCode());
        var delta = (await recorder.WaitForAsync(e => e.Delta is not null, before + 1)).Last();
        Assert.Equal(hero, delta.CharacterId);
        var sent = delta.Delta!["updatedAt"]!.GetValue<DateTimeOffset>();
        DateTimeOffset stored = default;
        await factory.WithDbAsync(async db => stored = await db.Characters.AsNoTracking().Where(c => c.Id == hero).Select(c => c.UpdatedAt).SingleAsync());
        Assert.Equal(stored.UtcTicks, sent.UtcTicks);
    }

    private static bool IsUpdate(HubEvent e) => e.Type == CampaignEventTypes.CharacterUpdated;

    private static string Party(MeasurementTable t) => $"/api/v1/systems/dnd5e/campaigns/{t.Scenario.CampaignId}/party";

    private static string Sheet(Guid hero) => ItemTestHelpers.Dnd5eCharacterUrl(hero);
}
