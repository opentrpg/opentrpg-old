using System.Net;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedLevelUpPrerequisitesTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-plan","name":"Example Plan","version":"1.0.0",
         "optionSets":[{"setId":"pact-boons","name":"Pact Boons","options":[{"index":"example-plan-lantern","name":"Pact of the Lantern",
           "description":["A lantern."],"localized":{"es":{"name":"Pacto del farol"}}}]}],
         "feats":[{"index":"example-plan-elven","name":"Elven Plan","description":["Elven."],"prerequisites":{"races":["elf"]}},
           {"index":"example-plan-tomed","name":"Tomed Plan","description":["Tomed."],"prerequisites":{"pactBoon":"pact-of-the-tome"}}]}
        """;

    [Fact]
    public async Task Level_up_reasons_name_races_and_the_current_pact_boon_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-plan");
        var hero = await ContentPackCreationTests.DraftAsync(s, "warlock", 2, new { str = 10, dex = 12, con = 14, @int = 10, wis = 10, cha = 16 }, "fiend");
        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        var plan = await ContentPackCreationTests.PlanAsync(s.Player, hero.Id);
        var answers = ContentPackCreationTests.Answers(plan, hero, c => c.Key == "pact-boon" ? new { key = c.Key, selected = new[] { "example-plan-lantern" } } : null);
        hero = await ContentPackCreationTests.ApplyAsync(s.Player, hero.Id, new { classIndex = "warlock", hitPointsRolled = 5, choices = answers });
        await ContentPackCreationTests.GrantAsync(s, hero.Id);

        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/level-up";
        var es = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, url, "es");
        var en = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, url, null);
        Assert.Equal("Requiere Pact of the Tome; tienes Pacto del farol.", Reason(es, "example-plan-tomed"));
        Assert.Equal("Requires Pact of the Tome; you have Pact of the Lantern.", Reason(en, "example-plan-tomed"));
        Assert.Contains("Elfo", Reason(es, "example-plan-elven"));
        Assert.Contains("Elf", Reason(en, "example-plan-elven"));
    }

    private static string Reason(JsonElement plan, string feat) =>
        plan.GetProperty("choices").EnumerateArray().Where(c => c.GetProperty("kind").GetString() == "AsiOrFeat")
            .SelectMany(c => c.GetProperty("options").EnumerateArray())
            .First(o => o.GetProperty("index").GetString() == feat).GetProperty("reason").GetString()!;
}
