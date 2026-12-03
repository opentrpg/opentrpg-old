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
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class PackReimportApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class PackReimportTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private static JsonObject Pack(string id, string version, IEnumerable<object>? feats = null, IEnumerable<object>? spells = null, object[]? renames = null)
    {
        var pack = new JsonObject
        {
            ["formatVersion"] = 1,
            ["id"] = id,
            ["name"] = "Brumas de ejemplo",
            ["version"] = version,
            ["feats"] = JsonSerializer.SerializeToNode(feats ?? [Feat(id, "paso-sereno", "Paso sereno", "Texto de ejemplo.")]),
            ["spells"] = JsonSerializer.SerializeToNode(spells ?? [Spell(id, "chispa", "Chispa"), Spell(id, "rocio", "Rocío")]),
            ["items"] = JsonSerializer.SerializeToNode(new[] { new { index = $"{id}-farol", name = "Farol de bruma", category = "AdventuringGear", costCp = 100, weightLb = 1 } }),
        };
        if (renames is not null)
        {
            pack["renames"] = JsonSerializer.SerializeToNode(renames);
        }

        return pack;
    }

    private static object Feat(string id, string suffix, string name, string text) =>
        new { index = $"{id}-{suffix}", name, description = new[] { text } };

    private static object Spell(string id, string suffix, string name, string text = "Conjuro ficticio.") => new
    {
        index = $"{id}-{suffix}",
        name,
        level = 0,
        school = "evocation",
        castingTime = "1 action",
        range = "30 feet",
        components = new[] { "V" },
        duration = "Instantaneous",
        description = new[] { text },
    };

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task<HttpResponseMessage> PostAsync(HttpClient admin, JsonNode pack, string query = "") =>
        await admin.PostAsync($"{PacksUrl}{query}", Json(pack));

    private static async Task<ContentPackReportDto> DryRunAsync(HttpClient admin, JsonNode pack)
    {
        var response = await PostAsync(admin, pack, "?dryRun=true");
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<ContentPackReportDto>())!;
    }

    private static async Task ImportAsync(HttpClient admin, JsonNode pack, bool confirm = false)
    {
        var response = await PostAsync(admin, pack, confirm ? "?confirm=true" : string.Empty);
        Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
    }

    private static async Task<CharacterDetailDto> HeroAsync(CampaignScenario s, string id, string? feat, string? spell, bool lantern = false)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Vela");
        var url = ItemTestHelpers.Dnd5eCharacterUrl(hero.Id);
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{url}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", subclassIndex = "champion", level = 3 } },
            baseAbilities = new { str = 14, dex = 14, con = 13, @int = 10, wis = 10, cha = 8 },
            spells = spell is null ? Array.Empty<object>() : [new { spellIndex = $"{id}-{spell}", classIndex = "fighter", isPrepared = true }],
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        if (feat is not null)
        {
            var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { hero.Id } });
            Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
            var level = await s.Player.Client.PostAsJsonAsync($"{url}/level-up", new
            {
                classIndex = "fighter",
                hitPointsRolled = 5,
                choices = new object[] { new { key = "asi", selected = new { feat = $"{id}-{feat}" } } },
            });
            Assert.True(level.StatusCode == HttpStatusCode.OK, await level.Content.ReadAsStringAsync());
        }

        if (lantern)
        {
            var items = await s.Dm.Client.GetFromJsonAsync<PagedResult<ItemSummaryDto>>("/api/v1/systems/dnd5e/catalog/items?search=farol%20de%20bruma&pageSize=100");
            var item = Assert.Single(items!.Items, i => i.Source == id);
            var added = await s.Dm.Client.PostAsJsonAsync($"/api/v1/characters/{hero.Id}/inventory", new { templateId = item.Id, quantity = 1 });
            Assert.Equal(HttpStatusCode.Created, added.StatusCode);
        }

        return await s.Player.GetCharacterAsync(hero.Id);
    }

    private static async Task<List<string>> ErrorsAsync(HttpResponseMessage response)
    {
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }
}
