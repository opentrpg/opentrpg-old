using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks.ResourcesPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ResourcesPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string CatalogUrl = "/api/v1/systems/dnd5e/catalog";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static readonly object FighterScores = new { str = 15, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 };

    private static CharacterResourceDto Resource(CharacterDetailDto character, string key) =>
        character.Resources.SingleOrDefault(r => r.Key == key)
        ?? throw new Xunit.Sdk.XunitException($"Sin recurso {key}: {string.Join(", ", character.Resources.Select(r => r.Key))}");

    private static async Task SpendAsync(CampaignScenario s, string url, Guid resourceId)
    {
        var response = await s.Player.Client.PostAsJsonAsync($"{url}/resources/{resourceId}/spend", new { amount = 1 });
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
    }

    private static async Task<RechargeRollResultDto> RechargeAsync(CampaignScenario s, string url, Guid resourceId, int value)
    {
        var response = await s.Player.Client.PostAsJsonAsync($"{url}/resources/{resourceId}/recharge-roll", new { value });
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<RechargeRollResultDto>())!;
    }

    private static async Task<LevelUpPlanDto> PlanAsync(CampaignScenario s, Guid characterId, string classIndex = "fighter") =>
        await GetAsync<LevelUpPlanDto>(s.Player.Client, $"{ItemTestHelpers.Dnd5eCharacterUrl(characterId)}/level-up?classIndex={classIndex}");

    private static async Task<LevelUpPlanDto> GrantAndPlanAsync(CampaignScenario s, Guid characterId, string classIndex = "fighter")
    {
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { characterId } });
        Assert.True(granted.StatusCode == HttpStatusCode.OK, await granted.Content.ReadAsStringAsync());
        return await PlanAsync(s, characterId, classIndex);
    }

    private static Task<HttpResponseMessage> PostLevelUpAsync(CampaignScenario s, Guid characterId, LevelUpPlanDto plan, object? improvement)
    {
        var choices = new List<object>();
        foreach (var choice in plan.Choices.Where(c => c.Required > 0))
        {
            if (choice.Kind == "AsiOrFeat")
            {
                choices.Add(new { key = choice.Key, selected = improvement ?? new { asi = new { str = 1, con = 1 } } });
            }
            else
            {
                choices.Add(new { key = choice.Key, selected = choice.Options.Where(o => o.Eligible && o.Requires is null).Take(choice.Required).Select(o => o.Index).ToArray() });
            }
        }

        return s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(characterId)}/level-up", new { classIndex = plan.ClassIndex, hitPointsRolled = 6, choices });
    }

    private static async Task<CharacterDetailDto> LevelUpAsync(CampaignScenario s, Guid characterId, object? improvement)
    {
        var plan = await GrantAndPlanAsync(s, characterId);
        var response = await PostLevelUpAsync(s, characterId, plan, improvement);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private async Task ImportAsync(HttpClient admin)
    {
        await ImportLock.WaitAsync();
        try
        {
            var existing = await GetAsync<List<ContentPackDto>>(admin, PacksUrl);
            foreach (var (id, pack) in new[] { (BaseId, BuildBase()), (Id, Build()) })
            {
                if (existing.Any(p => p.Id == id))
                {
                    continue;
                }

                var response = await admin.PostAsync(PacksUrl, Json(pack));
                Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
            }
        }
        finally
        {
            ImportLock.Release();
        }
    }

    private async Task<CampaignScenario> ScenarioAsync()
    {
        await ImportAsync(await factory.CreateAdminClientAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(BaseId, Id);
        return s;
    }

    private static async Task<CharacterDetailDto> DraftAsync(CampaignScenario s, string classIndex, int level, object scores, string? subclass = null)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, classIndex);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            raceIndex = "human",
            classes = new[] { new { classIndex, subclassIndex = subclass, level } },
            baseAbilities = scores,
            applyRacialBonuses = false,
            proficiencies = (classIndex == "wizard" ? new[] { "int", "wis" } : ["str", "con"])
                .Select(key => (object)new { type = "SavingThrow", key, expertise = false })
                .ToArray(),
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(character.Id)).StatusCode);
        return await s.Player.GetCharacterAsync(character.Id);
    }

    private static async Task<List<string>> ImportErrorsAsync(HttpClient admin, JsonObject pack)
    {
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        using var document = JsonDocument.Parse(body);
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task<T> GetAsync<T>(HttpClient client, string url)
    {
        var response = await client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, $"{url}: {await response.Content.ReadAsStringAsync()}");
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }
}
