using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class CohortPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string Id = "mesnada-ejemplo";

    private const string Subclass = "mesnada-ejemplo-capitania";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static JsonObject Archetype(string key, string name) => new()
    {
        ["key"] = key,
        ["name"] = name,
        ["featuresByLevel"] = new JsonObject { ["2"] = $"{name} 2.", ["6"] = $"{name} 6.", ["10"] = $"{name} 10.", ["14"] = $"{name} 14.", ["18"] = $"{name} 18." },
    };

    private static JsonObject Pack() => new()
    {
        ["formatVersion"] = 1,
        ["id"] = Id,
        ["name"] = "Mesnada de ejemplo",
        ["version"] = "1.0.0",
        ["classes"] = new JsonArray(new JsonObject
        {
            ["extends"] = "fighter",
            ["subclasses"] = new JsonArray(new JsonObject
            {
                ["index"] = Subclass,
                ["name"] = "Capitanía de ejemplo",
                ["flavor"] = "Arquetipo marcial",
                ["description"] = new JsonArray("Texto de ejemplo."),
                ["levels"] = new JsonArray(new JsonObject
                {
                    ["level"] = 3,
                    ["features"] = new JsonArray(new JsonObject
                    {
                        ["index"] = "mesnada-ejemplo-escolta",
                        ["name"] = "Escolta de ejemplo",
                        ["description"] = new JsonArray("Texto de ejemplo: una escolta te sigue."),
                        ["companion"] = new JsonObject
                        {
                            ["creatures"] = new JsonObject { ["filter"] = new JsonObject { ["types"] = new JsonArray("humanoid"), ["maxChallengeRating"] = 0.25 } },
                            ["stats"] = new JsonObject { ["hitPoints"] = "self:hp+(owner:classLevel-1)d(self:hitDie)+(owner:classLevel-1)*self:mod:con" },
                            ["growth"] = new JsonObject
                            {
                                ["abilityImprovements"] = "withOwner",
                                ["archetypes"] = new JsonArray(Archetype("escudero", "Escudero"), Archetype("vigia", "Vigía")),
                            },
                        },
                    }),
                }),
            }),
        }),
    };

    private async Task<CampaignScenario> ScenarioAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            if (!(await admin.GetStringAsync(PacksUrl)).Contains($"\"{Id}\"", StringComparison.Ordinal))
            {
                var response = await admin.PostAsync(PacksUrl, new StringContent(Pack().ToJsonString(), Encoding.UTF8, "application/json"));
                Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
            }
        }
        finally
        {
            ImportLock.Release();
        }

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(Id);
        return s;
    }

    private static async Task<Guid> CaptainAsync(CampaignScenario s, bool roll)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Capitana");
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", subclassIndex = Subclass, level = 3 } },
            baseAbilities = new { str = 16, dex = 12, con = 14, @int = 10, wis = 12, cha = 10 },
            applyRacialBonuses = false,
            hpMode = roll ? "Roll" : "Fixed",
            overrides = roll ? new[] { new { field = "hitPointsMax", value = 30 } } : null,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        return hero.Id;
    }

    private static Task<HttpResponseMessage> PutAsync(SignedInUser actor, Guid id, string url, object body) =>
        actor.Client.PutAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}{url}", body);

    private static async Task<CharacterDetailDto> OkAsync(Task<HttpResponseMessage> request)
    {
        var response = await request;
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static async Task<CharacterDetailDto> LevelUpWithImprovementAsync(CampaignScenario s, Guid id)
    {
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { id } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
        var plan = await s.Player.Client.GetFromJsonAsync<JsonElement>($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up");
        var key = plan.GetProperty("choices").EnumerateArray().Single(c => c.GetProperty("kind").GetString() == "AsiOrFeat").GetProperty("key").GetString();
        var choices = new[] { new { key, selected = new { asi = new { str = 2 } } } };
        return await OkAsync(s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up", new { hitPointsRolled = 6, choices }));
    }
}
