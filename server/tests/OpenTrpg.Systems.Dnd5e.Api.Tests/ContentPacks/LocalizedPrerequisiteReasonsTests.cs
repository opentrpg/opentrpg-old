using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedPrerequisiteReasonsTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-keen","name":"Example Keen","version":"1.0.0",
         "feats":[{"index":"example-keen-root","name":"Keen Root","description":["You root."],"localized":{"es":{"name":"Raíz aguda"}}},
           {"index":"example-keen-branch","name":"Keen Branch","description":["You branch."],"prerequisites":{"options":["example-keen-root"]},
            "localized":{"es":{"name":"Rama aguda"}}}]}
        """;

    [Fact]
    public async Task Option_prerequisite_reasons_name_the_option_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-keen");
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 3, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 }, "champion");
        await LevelAsync(s, hero.Id, new { key = "asi", selected = new { feat = "example-keen-root" } });

        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/retraining";
        Assert.Equal("Requiere Raíz aguda.", BranchReason(await GetAsync(s.Dm, url, "es")));
        Assert.Equal("Requires Keen Root.", BranchReason(await GetAsync(s.Dm, url, null)));

        await LevelAsync(s, hero.Id);
        await LevelAsync(s, hero.Id, new { key = "asi", selected = new { feat = "example-keen-branch" } });
        var choiceId = (await GetAsync(s.Dm, url, null)).GetProperty("choices").EnumerateArray()
            .Single(c => c.GetProperty("level").GetInt32() == 4).GetProperty("choiceId").GetGuid();
        var retrained = await s.Dm.Client.PostAsJsonAsync(url, new { choiceId, asi = new { str = 2 } });
        Assert.True(retrained.StatusCode == HttpStatusCode.OK, await retrained.Content.ReadAsStringAsync());

        Assert.Equal("Requiere Raíz aguda.", InvalidReason(await GetAsync(s.Player, ItemTestHelpers.CharacterUrl(hero.Id), "es")));
        Assert.Equal("Requires Keen Root.", InvalidReason(await GetAsync(s.Player, ItemTestHelpers.CharacterUrl(hero.Id), null)));
        Assert.Equal("Requiere Raíz aguda.", InvalidReason(await GetAsync(s.Player, $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/invalid-choices", "es"), "invalid"));
    }

    private static async Task LevelAsync(CampaignScenario s, Guid id, params object[] choices)
    {
        await ContentPackCreationTests.GrantAsync(s, id);
        await ContentPackCreationTests.ApplyAsync(s.Player, id, new { classIndex = "fighter", hitPointsRolled = 6, choices });
    }

    private static string? BranchReason(JsonElement retraining) =>
        retraining.GetProperty("choices").EnumerateArray().Single().GetProperty("feats").EnumerateArray()
            .Single(f => f.GetProperty("index").GetString() == "example-keen-branch").GetProperty("reason").GetString();

    private static string? InvalidReason(JsonElement detail, string property = "invalidChoices") =>
        detail.GetProperty(property).EnumerateArray()
            .Single(i => i.GetProperty("item").GetProperty("index").GetString() == "example-keen-branch").GetProperty("reason").GetString();

    internal static async Task<JsonElement> GetAsync(SignedInUser actor, string url, string? acceptLanguage)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, url);
        if (acceptLanguage is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", acceptLanguage);
        }

        var response = await actor.Client.SendAsync(request);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return await response.Content.ReadFromJsonAsync<JsonElement>();
    }
}
