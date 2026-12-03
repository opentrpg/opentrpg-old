using System.Net;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedOriginPrerequisitesTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-heir","name":"Example Heir","version":"1.0.0",
         "classes":[{"index":"example-heir-adept","name":"Heir Adept","hitDie":6,"auxiliary":true,"prerequisites":{"races":["elf"]},"localized":{"es":{"name":"Adepto heredero"}},
           "levels":[{"level":1,"features":[{"index":"example-heir-veil","name":"Veil","description":["A veil."]}]}]}],
         "races":[{"index":"example-heir-folk","name":"Heir Folk","speed":30,"size":"Medium","languages":["Common"],"choices":{"feats":{"choose":1}}}],
         "feats":[{"index":"example-heir-elven","name":"Heir Elven","description":["Elven."],"prerequisites":{"races":["elf"]}}]}
        """;

    [Fact]
    public async Task Origin_feat_reasons_and_class_prerequisite_texts_name_races_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-heir");
        var hero = await ContentPackCreationTests.OriginDraftAsync(s, "example-heir-folk", null, "fighter", 1);

        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/origin-choices";
        Assert.Equal("Requiere ser Elfo.", FeatReason(await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, url, "es")));
        Assert.Equal("Requires being Elf.", FeatReason(await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, url, null)));

        var classUrl = "/api/v1/systems/dnd5e/catalog/classes/example-heir-adept";
        Assert.Equal("Ser Elfo", (await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, classUrl, "es")).GetProperty("prerequisitesText").GetString());
        Assert.Equal("Being Elf", (await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, classUrl, null)).GetProperty("prerequisitesText").GetString());

        var patch = new { classes = new object[] { new { classIndex = "fighter", level = 1 }, new { classIndex = "example-heir-adept", level = 2 } } };
        var sheetUrl = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet";
        Assert.Contains("Adepto heredero", await LocalizedChoiceErrorsTests.ErrorAsync(s.Dm, HttpMethod.Patch, sheetUrl, patch, "es"));
        Assert.Contains("Heir Adept", await LocalizedChoiceErrorsTests.ErrorAsync(s.Dm, HttpMethod.Patch, sheetUrl, patch, null));
    }

    private static string? FeatReason(JsonElement plan) =>
        plan.GetProperty("choices").EnumerateArray().Single(c => c.GetProperty("key").GetString() == "race.feat")
            .GetProperty("options").EnumerateArray().Single(o => o.GetProperty("index").GetString() == "example-heir-elven")
            .GetProperty("reason").GetString();
}
