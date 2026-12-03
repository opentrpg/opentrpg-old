using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Campaigns;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class OptionalRulesPackTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string PackId = "reglas-casa";

    [Fact]
    public async Task Invalid_optional_rules_are_reported_with_their_path()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Pack("reglas-malas", """
            [
              { "index": "reglas-malas-a", "kind": "luck", "name": "A", "description": ["x"] },
              { "index": "reglas-malas-b", "kind": "inspirationStack", "name": "B", "description": ["x"] },
              { "index": "reglas-malas-c", "kind": "desperationPoints", "name": "C", "description": ["x"],
                "parameters": [{ "index": "max", "name": "Maximum", "min": 1, "max": 5, "default": 9 }] },
              { "index": "reglas-malas-d", "kind": "inspirationStack", "name": "D",
                "parameters": [{ "index": "max", "name": "Maximum", "min": 2, "max": 5, "default": 3 }] },
              { "index": "reglas-malas-e", "kind": "inspirationStack", "name": "E", "description": ["x"],
                "parameters": [{ "index": "max", "min": 2, "max": 5, "default": 3 }] }
            ]
            """);

        var response = await admin.PostAsync(PacksUrl, new StringContent(pack.ToJsonString(), Encoding.UTF8, "application/json"));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        var errors = document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
        foreach (var path in new[] { "optionalRules[0].kind:", "optionalRules[1].parameters:", "optionalRules[2].parameters[0].default:", "optionalRules[3].description:", "optionalRules[4].parameters[0].name:" })
        {
            Assert.Contains(errors, e => e.StartsWith(path, StringComparison.Ordinal));
        }
    }

    [Fact]
    public async Task A_pack_with_starter_feats_must_declare_the_starter_feats_rule()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Pack("reglas-sin-inicio", "[]");
        pack.Remove("optionalRules");

        var response = await admin.PostAsync(PacksUrl, new StringContent(pack.ToJsonString(), Encoding.UTF8, "application/json"));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        Assert.Contains(document.RootElement.GetProperty("errors").EnumerateArray(), e => e.GetString()!.StartsWith("feats:", StringComparison.Ordinal));
    }

    [Fact]
    public async Task A_dm_turns_on_pack_rules_that_raise_inspiration_and_add_desperation_points()
    {
        var admin = await factory.CreateAdminClientAsync();
        var imported = await admin.PostAsync(PacksUrl, new StringContent(Pack(PackId, """
            [
              { "index": "reglas-casa-inspiracion", "kind": "inspirationStack", "name": "Stacked inspiration",
                "localizedNames": { "es": "Inspiración acumulable" }, "description": ["Inspiration stacks."],
                "parameters": [{ "index": "max", "name": "Maximum", "localizedNames": { "es": "Máximo" }, "min": 2, "max": 10, "default": 3 }] },
              { "index": "reglas-casa-desesperacion", "kind": "desperationPoints", "name": "Desperation points", "description": ["Points of despair."],
                "parameters": [{ "index": "max", "name": "Maximum", "min": 1, "max": 5, "default": 5 }] }
            ]
            """).ToJsonString(), Encoding.UTF8, "application/json"));
        Assert.True(imported.IsSuccessStatusCode, await imported.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        var rulesUrl = $"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/rules";
        Assert.Empty((await s.Player.Client.GetFromJsonAsync<CampaignRulesDto>(rulesUrl))!.OptionalRules);
        await s.EnablePacksAsync(PackId);
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, "Inspirada");

        var listed = (await s.Player.Client.GetFromJsonAsync<CampaignRulesDto>(rulesUrl))!.OptionalRules.Where(r => r.Kind != "starterFeats").ToList();
        Assert.Equal([("reglas-casa-desesperacion", false), ("reglas-casa-inspiracion", false)], listed.Select(r => (r.Index, r.Enabled)));
        Assert.Equal((3, "Maximum"), (listed[1].Values["max"], listed[1].Parameters[0].Name));
        using var spanish = new HttpRequestMessage(HttpMethod.Get, rulesUrl);
        spanish.Headers.AcceptLanguage.ParseAdd("es");
        var inSpanish = (await (await s.Player.Client.SendAsync(spanish)).Content.ReadFromJsonAsync<CampaignRulesDto>())!;
        Assert.Equal("Máximo", inSpanish.OptionalRules.Single(r => r.Index == "reglas-casa-inspiracion").Parameters[0].Name);
        var asPlayer = await s.Player.Client.PutAsJsonAsync(rulesUrl, new { optionalRules = new[] { new { index = "reglas-casa-inspiracion", enabled = true } } });
        var unknown = await s.Dm.Client.PutAsJsonAsync(rulesUrl, new { optionalRules = new[] { new { index = "reglas-casa-nada", enabled = true } } });
        var outOfRange = await s.Dm.Client.PutAsJsonAsync(rulesUrl, new { optionalRules = new[] { new { index = "reglas-casa-inspiracion", enabled = true, values = new { max = 11 } } } });
        Assert.Equal((HttpStatusCode.Forbidden, HttpStatusCode.BadRequest, HttpStatusCode.BadRequest), (asPlayer.StatusCode, unknown.StatusCode, outOfRange.StatusCode));

        var on = await s.Dm.Client.PutAsJsonAsync(rulesUrl, new
        {
            optionalRules = new object[]
            {
                new { index = "reglas-casa-inspiracion", enabled = true, values = new { max = 4 } },
                new { index = "reglas-casa-desesperacion", enabled = true },
            },
        });
        var enabled = (await on.Content.ReadFromJsonAsync<CampaignRulesDto>())!.OptionalRules.Where(r => r.Kind != "starterFeats").ToList();
        Assert.All(enabled, r => Assert.True(r.Enabled));
        Assert.Equal(4, enabled.Single(r => r.Index == "reglas-casa-inspiracion").Values["max"]);

        var given = await PatchCombatAsync(s.Dm, character.Id, new { inspirationPoints = 4, desperationPoints = 2 });
        Assert.Equal((4, 4, 2, 5), (given.InspirationPoints, given.InspirationMax, given.DesperationPoints, given.DesperationMax));
        var tooMany = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/combat", new { inspirationPoints = 5 });
        Assert.Equal(HttpStatusCode.BadRequest, tooMany.StatusCode);

        await s.Dm.Client.PutAsJsonAsync(rulesUrl, new { optionalRules = new[] { new { index = "reglas-casa-desesperacion", enabled = false } } });
        var detail = (await s.Player.Client.GetFromJsonAsync<CharacterDetailDto>(ItemTestHelpers.CharacterUrl(character.Id)))!;
        Assert.Equal((4, null, null), (detail.InspirationMax, detail.DesperationPoints, detail.DesperationMax));
    }

    private static JsonObject Pack(string id, string optionalRules)
    {
        var json = CreationPack.Build().ToJsonString().Replace(CreationPack.Id, id, StringComparison.Ordinal);
        var pack = JsonNode.Parse(json)!.AsObject();
        var rules = JsonNode.Parse(optionalRules)!.AsArray();
        rules.Add(pack["optionalRules"]![0]!.DeepClone());
        pack["optionalRules"] = rules;
        return pack;
    }

    private static async Task<CharacterDetailDto> PatchCombatAsync(SignedInUser actor, Guid id, object body)
    {
        var response = await actor.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/combat", body);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
