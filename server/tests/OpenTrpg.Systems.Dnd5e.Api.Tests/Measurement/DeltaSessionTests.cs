using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed class DeltaSessionTests(MeasurementApiFactory factory) : IClassFixture<MeasurementApiFactory>
{
    private const string Outdated = "outdated";

    [Fact]
    public async Task Tracking_deltas_patch_every_client_and_a_version_gap_refetches()
    {
        await using var t = await MeasurementTable.CreateAsync(factory, MeasurementMode.Delta);
        t.Ledger.Clock.Segment = MeasurementSegments.Session;
        for (var i = 0; i < 4; i++)
        {
            var hero = t.Heroes[i].Id;
            var secondWind = t.Heroes[i].Resources.Single(r => r.Key == "second-wind").Id;
            await t.ActAsync(SessionScript.HitPoints, () => t.Players[i].Client.PatchAsJsonAsync($"{Sheet(hero)}/combat", new { hitPointsCurrent = 15 + i }));
            await t.ActAsync(SessionScript.ResourceUse, () => t.Players[i].Client.PostAsync($"{Sheet(hero)}/resources/{secondWind}/spend", null));
            await t.ActAsync(SessionScript.HitPoints, () => t.Scenario.Dm.Client.PostAsJsonAsync($"{Party(t)}/adjust", new[] { new { characterId = hero, hitPointsDelta = -2, temporaryHitPoints = 3 } }));
        }

        await t.ActAsync(SessionScript.Condition, () => t.Scenario.Dm.Client.PatchAsJsonAsync($"{Sheet(t.Heroes[0].Id)}/combat", new { conditions = new[] { new { index = "prone" } } }));
        t.PlayerClients[0].Outdate(t.Heroes[0].Id);
        t.Dm.Outdate(t.Heroes[0].Id);
        await t.ActAsync(Outdated, () => t.Scenario.Dm.Client.PostAsJsonAsync($"{Party(t)}/adjust", new[] { new { characterId = t.Heroes[0].Id, hitPointsDelta = 1 } }));

        var requests = t.Ledger.Http.Where(r => r.Segment == MeasurementSegments.Session).ToList();
        Assert.DoesNotContain(requests, r => r.Action is SessionScript.HitPoints or SessionScript.ResourceUse);
        Assert.Contains(requests, r => r.Action == SessionScript.Condition);
        var hero0 = t.Heroes[0].Id;
        var refetched = requests.Where(r => r.Action == Outdated).Select(r => $"{r.Client} {r.Path}").Order().ToList();
        Assert.Equal(
            [
                $"dm {Party(t)}",
                $"player1 /api/v1/campaigns/{t.Scenario.CampaignId}/characters/{hero0}",
                $"player1 {ItemTestHelpers.CharacterUrl(hero0)}",
                $"player1 {ItemTestHelpers.InventoryUrl(hero0)}",
            ],
            refetched);
        foreach (var client in t.Clients)
        {
            Assert.Empty(await client.DivergentAsync());
        }
    }

    private static string Party(MeasurementTable t) => $"/api/v1/systems/dnd5e/campaigns/{t.Scenario.CampaignId}/party";

    private static string Sheet(Guid hero) => ItemTestHelpers.Dnd5eCharacterUrl(hero);
}
