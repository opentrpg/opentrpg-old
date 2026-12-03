using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Campaigns;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class CreationRulesPackTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string CatalogUrl = "/api/v1/systems/dnd5e/catalog";
    private const string PackId = "metodos-casa";

    [Fact]
    public async Task Invalid_ability_score_methods_and_hit_point_modes_are_reported_with_their_path()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Pack("metodos-malos", """
            [
              { "index": "metodos-malos-a", "kind": "roll", "name": "A", "dice": "4x6" },
              { "index": "metodos-malos-b", "kind": "array", "name": "B", "values": [15, 14, 13, 12, 10] },
              { "index": "metodos-malos-c", "kind": "pointBuy", "name": "C", "budget": 10, "min": 8, "max": 9, "costs": { "8": 0 } },
              { "index": "metodos-malos-d", "kind": "array", "name": "D", "values": [10, 10, 10, 10, 10, 10], "budget": 3 }
            ]
            """, """[{ "index": "metodos-malos-media", "kind": "average", "name": "Average" }]""");

        var response = await admin.PostAsync(PacksUrl, new StringContent(pack.ToJsonString(), Encoding.UTF8, "application/json"));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        var errors = document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
        foreach (var path in new[]
                 {
                     "abilityScoreMethods[0].dice:", "abilityScoreMethods[1].values:", "abilityScoreMethods[2].costs.9:",
                     "abilityScoreMethods[3].budget:", "hitPointModes[0].kind:",
                 })
        {
            Assert.Contains(errors, e => e.StartsWith(path, StringComparison.Ordinal));
        }
    }

    [Fact]
    public async Task Pack_methods_check_the_base_scores_and_the_campaign_limits_the_hit_point_modes()
    {
        var admin = await factory.CreateAdminClientAsync();
        var imported = await admin.PostAsync(PacksUrl, new StringContent(Pack(PackId, """
            [
              { "index": "metodos-casa-tirada", "kind": "roll", "name": "Invented roll", "dice": "5d4", "drop": 2 },
              { "index": "metodos-casa-lista", "kind": "array", "name": "Invented list", "values": [14, 13, 12, 11, 10, 9] },
              { "index": "metodos-casa-compra", "kind": "pointBuy", "name": "Invented buy", "budget": 20, "min": 8, "max": 14,
                "costs": { "8": 0, "9": 1, "10": 2, "11": 3, "12": 4, "13": 6, "14": 8 } }
            ]
            """, null).ToJsonString(), Encoding.UTF8, "application/json"));
        Assert.True(imported.IsSuccessStatusCode, await imported.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        var scoped = $"?campaignId={s.CampaignId}";
        Assert.Empty((await s.Player.Client.GetFromJsonAsync<List<AbilityScoreMethodDto>>($"{CatalogUrl}/ability-score-methods{scoped}"))!);
        Assert.Equal(["fixed", "roll"], (await s.Player.Client.GetFromJsonAsync<List<HitPointModeDto>>($"{CatalogUrl}/hit-point-modes{scoped}"))!.Select(m => m.Kind));
        await s.EnablePacksAsync(PackId);
        var methods = (await s.Player.Client.GetFromJsonAsync<List<AbilityScoreMethodDto>>($"{CatalogUrl}/ability-score-methods{scoped}"))!;
        Assert.Equal((5, 4, 2), (methods.Single(m => m.Kind == "roll").Count!.Value, methods.Single(m => m.Kind == "roll").Sides!.Value, methods.Single(m => m.Kind == "roll").Drop!.Value));
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, "Metodica");

        Assert.Equal(HttpStatusCode.OK, await PatchAsync(s, character.Id, "metodos-casa-lista", 9, 14, 12, 13, 10, 11));
        Assert.Equal(HttpStatusCode.BadRequest, await PatchAsync(s, character.Id, "metodos-casa-lista", 15, 14, 12, 13, 10, 11));
        Assert.Equal(HttpStatusCode.OK, await PatchAsync(s, character.Id, "metodos-casa-compra", 14, 13, 8, 8, 9, 9));
        Assert.Equal(HttpStatusCode.BadRequest, await PatchAsync(s, character.Id, "metodos-casa-compra", 14, 14, 13, 8, 8, 8));
        Assert.Equal(HttpStatusCode.OK, await PatchAsync(s, character.Id, "metodos-casa-tirada", 3, 12, 7, 8, 9, 10));
        Assert.Equal(HttpStatusCode.BadRequest, await PatchAsync(s, character.Id, "metodos-casa-tirada", 13, 12, 7, 8, 9, 10));
        Assert.Equal(HttpStatusCode.BadRequest, await PatchAsync(s, character.Id, "metodos-casa-nada", 10, 10, 10, 10, 10, 10));

        var rulesUrl = $"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/rules";
        Assert.All((await s.Player.Client.GetFromJsonAsync<CampaignRulesDto>(rulesUrl))!.HitPointModes, m => Assert.True(m.Allowed));
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.PutAsJsonAsync(rulesUrl, new { hitPointModes = new[] { "average" } })).StatusCode);
        var onlyFixed = await s.Dm.Client.PutAsJsonAsync(rulesUrl, new { hitPointModes = new[] { "fixed" } });
        Assert.Equal([("fixed", true), ("roll", false)], (await onlyFixed.Content.ReadFromJsonAsync<CampaignRulesDto>())!.HitPointModes.Select(m => (m.Kind, m.Allowed)));
        var rolled = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new { hpMode = "Roll" });
        var fixedMode = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new { hpMode = "Fixed" });
        Assert.Equal((HttpStatusCode.BadRequest, HttpStatusCode.OK), (rolled.StatusCode, fixedMode.StatusCode));
    }

    private static async Task<HttpStatusCode> PatchAsync(CampaignScenario s, Guid id, string method, params int[] scores)
    {
        var response = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new
        {
            abilityScoreMethod = method,
            baseAbilities = new { str = scores[0], dex = scores[1], con = scores[2], @int = scores[3], wis = scores[4], cha = scores[5] },
        });
        return response.StatusCode;
    }

    private static JsonObject Pack(string id, string methods, string? modes)
    {
        var json = CreationPack.Build().ToJsonString().Replace(CreationPack.Id, id, StringComparison.Ordinal);
        var pack = JsonNode.Parse(json)!.AsObject();
        pack["abilityScoreMethods"] = JsonNode.Parse(methods);
        if (modes is not null)
        {
            pack["hitPointModes"] = JsonNode.Parse(modes);
        }

        return pack;
    }
}
