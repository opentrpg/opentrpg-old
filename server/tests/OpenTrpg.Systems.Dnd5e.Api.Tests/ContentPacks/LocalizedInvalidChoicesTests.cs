using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedInvalidChoicesTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-shown","name":"Example Shown","version":"1.0.0",
         "feats":[{"index":"example-shown-root","name":"Shown Root","description":["You root."],"localized":{"es":{"name":"Raíz mostrada"}}},
           {"index":"example-shown-branch","name":"Shown Branch","description":["You branch."],"prerequisites":{"options":["example-shown-root"]},
            "localized":{"es":{"name":"Rama mostrada"}}}]}
        """;

    [Fact]
    public async Task Invalid_choices_name_the_picked_option_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-shown");
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 3, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 }, "champion");
        await LevelAsync(s, hero.Id, new { key = "asi", selected = new { feat = "example-shown-root" } });
        await LevelAsync(s, hero.Id);
        await LevelAsync(s, hero.Id, new { key = "asi", selected = new { feat = "example-shown-branch" } });
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/retraining";
        var choiceId = (await LocalizedPrerequisiteReasonsTests.GetAsync(s.Dm, url, null)).GetProperty("choices").EnumerateArray()
            .Single(c => c.GetProperty("level").GetInt32() == 4).GetProperty("choiceId").GetGuid();
        var retrained = await s.Dm.Client.PostAsJsonAsync(url, new { choiceId, asi = new { str = 2 } });
        Assert.True(retrained.StatusCode == HttpStatusCode.OK, await retrained.Content.ReadAsStringAsync());

        Assert.Equal("Rama mostrada", ItemName(await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(hero.Id), "es"), "invalidChoices"));
        Assert.Equal("Shown Branch", ItemName(await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(hero.Id), null), "invalidChoices"));
        var planned = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/invalid-choices", "es");
        Assert.Equal("Rama mostrada", ItemName(planned, "invalid"));
        Assert.Contains("Rama mostrada", planned.GetProperty("choices").EnumerateArray().Single().GetProperty("name").GetString());
    }

    private static async Task LevelAsync(CampaignScenario s, Guid id, params object[] choices)
    {
        await ContentPackCreationTests.GrantAsync(s, id);
        await ContentPackCreationTests.ApplyAsync(s.Player, id, new { classIndex = "fighter", hitPointsRolled = 6, choices });
    }

    private static string? ItemName(JsonElement detail, string property) =>
        detail.GetProperty(property).EnumerateArray().Single().GetProperty("item").GetProperty("name").GetString();
}
