using System.Net;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedPrerequisiteFactsTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-facts","name":"Example Facts","version":"1.0.0",
         "spells":[{"index":"example-facts-spark","name":"Facts Spark","level":0,"school":"evocation","castingTime":"1 action",
           "range":"30 feet","duration":"Instantaneous","classes":["wizard"],"description":["A spark."],"localized":{"es":{"name":"Chispa de hechos"}}}],
         "feats":[{"index":"example-facts-elven","name":"Elven Facts","description":["Elven."],"prerequisites":{"races":["elf"]}},
           {"index":"example-facts-sparked","name":"Sparked Facts","description":["Sparked."],"prerequisites":{"cantrip":"example-facts-spark"}}]}
        """;

    [Fact]
    public async Task Race_and_cantrip_prerequisite_reasons_name_them_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-facts");
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 3, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 }, "champion");
        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        await ContentPackCreationTests.ApplyAsync(s.Player, hero.Id, new { classIndex = "fighter", hitPointsRolled = 6, choices = new object[] { new { key = "asi", selected = new { asi = new { str = 2 } } } } });

        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/retraining";
        var es = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Dm, url, "es");
        var en = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Dm, url, null);
        Assert.Equal("Requiere ser Elfo.", Reason(es, "example-facts-elven"));
        Assert.Equal("Requires being Elf.", Reason(en, "example-facts-elven"));
        Assert.Equal("Requiere el truco Chispa de hechos.", Reason(es, "example-facts-sparked"));
        Assert.Equal("Requires the cantrip Facts Spark.", Reason(en, "example-facts-sparked"));
    }

    private static string? Reason(JsonElement retraining, string feat) =>
        retraining.GetProperty("choices").EnumerateArray().Single().GetProperty("feats").EnumerateArray()
            .Single(f => f.GetProperty("index").GetString() == feat).GetProperty("reason").GetString();
}
