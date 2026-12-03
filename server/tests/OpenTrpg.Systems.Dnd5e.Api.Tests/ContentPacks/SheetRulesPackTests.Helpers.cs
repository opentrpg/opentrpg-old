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
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks.SheetRulesPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class SheetRulesPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string CatalogUrl = "/api/v1/systems/dnd5e/catalog";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static readonly object LookoutScores = new { str = 10, dex = 14, con = 14, @int = 10, wis = 16, cha = 8 };

    private async Task ImportAsync(HttpClient admin)
    {
        await ImportLock.WaitAsync();
        try
        {
            if ((await GetAsync<List<ContentPackDto>>(admin, PacksUrl)).Any(p => p.Id == Id))
            {
                return;
            }

            var response = await admin.PostAsync(PacksUrl, Json(Build()));
            Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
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
        await s.EnablePacksAsync(Id);
        return s;
    }

    private static async Task<CharacterDetailDto> DraftAsync(
        CampaignScenario s, string classIndex, int level, object scores, string? subclass = null, string? race = null, string[]? weapons = null)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, classIndex);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            raceIndex = race,
            classes = new[] { new { classIndex, subclassIndex = subclass, level } },
            baseAbilities = scores,
            applyRacialBonuses = false,
            proficiencies = Saves(classIndex)
                .Concat((weapons ?? []).Select(key => (object)new { type = "Weapon", key, expertise = false }))
                .ToArray(),
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(character.Id)).StatusCode);
        return await s.Player.GetCharacterAsync(character.Id);
    }

    private static object[] Saves(string classIndex) =>
        (classIndex switch { "sorcerer" => new[] { "con", "cha" }, _ => ["str", "con"] })

        .Select(key => (object)new { type = "SavingThrow", key, expertise = false })

        .ToArray();

    private static async Task<Guid> EquipAsync(CampaignScenario s, Guid characterId, string name)
    {
        var item = await s.Dm.AddItemAsync(characterId, new { templateId = await s.Player.SrdItemIdAsync(name), quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(characterId, item.Id, new { equipped = true })).StatusCode);
        return item.Id;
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
