using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public static class SessionScript
{
    public const string HitPoints = "hp.change";
    public const string ResourceUse = "resource.use";
    public const string Condition = "condition.set";
    public const string RestRequest = "rest.request";
    public const string RestApproval = "rest.approve";
    public const string LevelGrant = "level.grant";
    public const string SecretMessage = "message.secret";
    public const string PartyMessage = "message.party";

    public static async Task HitPointsAsync(MeasurementTable t)
    {
        for (var i = 0; i < 30; i++)
        {
            var target = i % 4;
            var hero = t.Heroes[target].Id;
            await t.ActAsync(HitPoints, () => i % 3 == 0
                ? OkAsync(t.Scenario.Dm.Client.PostAsJsonAsync($"{Party(t)}/adjust", new[] { new { characterId = hero, hitPointsDelta = i % 2 == 0 ? -2 : 1 } }))
                : OkAsync(t.Players[target].Client.PatchAsJsonAsync($"{Sheet(hero)}/combat", new { hitPointsCurrent = 20 - (i % 5) })));
        }
    }

    public static async Task ResourcesAsync(MeasurementTable t)
    {
        for (var i = 0; i < 20; i++)
        {
            var target = i % 4;
            var hero = t.Heroes[target];
            var secondWind = hero.Resources.Single(r => r.Key == "second-wind").Id;
            var spend = i / 4 % 2 == 0;
            var verb = spend ? "spend" : "restore";
            var actor = spend && target != 3 ? t.Players[target] : t.Scenario.Dm;
            await t.ActAsync(ResourceUse, () => OkAsync(actor.Client.PostAsync($"{Sheet(hero.Id)}/resources/{secondWind}/{verb}", null)));
        }
    }

    public static async Task ConditionsAsync(MeasurementTable t)
    {
        for (var i = 0; i < 5; i++)
        {
            var hero = t.Heroes[i % 4].Id;
            object[] conditions = i < 4 ? [new { index = i % 2 == 0 ? "poisoned" : "prone" }] : [];
            await t.ActAsync(Condition, () => OkAsync(t.Scenario.Dm.Client.PatchAsJsonAsync($"{Sheet(hero)}/combat", new { conditions })));
        }
    }

    public static async Task RestsAsync(MeasurementTable t)
    {
        object[] asks = [new { kind = "short", hitDice = new Dictionary<string, int> { ["fighter"] = 1 } }, new { kind = "long" }];
        for (var i = 0; i < asks.Length; i++)
        {
            var hero = t.Heroes[i].Id;
            var player = t.Players[i];
            Guid request = default;
            await t.ActAsync(RestRequest, async () =>
            {
                var response = await OkAsync(player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(hero)}/rest-requests", asks[i]));
                request = (await response.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("id").GetGuid();
            });
            await t.ActAsync(RestApproval, () => OkAsync(t.Scenario.Dm.Client.PostAsync($"/api/v1/rest-requests/{request}/approve", null)));
        }
    }

    public static Task LevelAsync(MeasurementTable t) =>
        t.ActAsync(LevelGrant, () => OkAsync(t.Scenario.Dm.Client.PostAsJsonAsync($"{Party(t)}/grant-level", new { characterIds = new[] { t.Heroes[2].Id } })));

    public static async Task MessagesAsync(MeasurementTable t)
    {
        for (var i = 0; i < 10; i++)
        {
            var party = i % 3 == 0;
            Guid[] recipients = party ? [.. t.Heroes.Select(h => h.Id)] : [t.Heroes[i % 4].Id];
            await t.ActAsync(party ? PartyMessage : SecretMessage, () => OkAsync(t.Scenario.Dm.Client.PostAsJsonAsync(
                $"{t.Scenario.Url}/messages",
                new { characterIds = recipients, body = party ? $"Aviso {i} para el grupo." : $"Secreto {i}." })));
        }
    }

    private static string Party(MeasurementTable t) => $"/api/v1/systems/dnd5e/campaigns/{t.Scenario.CampaignId}/party";

    private static string Sheet(Guid hero) => ItemTestHelpers.Dnd5eCharacterUrl(hero);

    private static async Task<HttpResponseMessage> OkAsync(Task<HttpResponseMessage> call)
    {
        var response = await call;
        Assert.True(response.IsSuccessStatusCode, await response.Content.ReadAsStringAsync());
        return response;
    }
}
