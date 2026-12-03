using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedStoredChoicesTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-stored","name":"Example Stored","version":"1.0.0",
         "classes":[{"extends":"fighter","levelChoices":[{"level":3,"key":"example-stored-ward","name":"Ward Pick","kind":"Skill","choose":1,
           "from":["athletics","acrobatics"],"localized":{"es":{"name":"Elección de guarda"}}}]}],
         "races":[{"index":"example-stored-folk","name":"Stored Folk","speed":30,"size":"Medium","languages":["Common"],
           "choices":{"skills":[{"key":"keen","choose":1,"from":["athletics"]}]}}]}
        """;

    [Fact]
    public async Task Stored_choices_are_named_in_the_request_language_when_read()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-stored");

        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 2, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 });
        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        var plan = await ContentPackCreationTests.PlanAsync(s.Player, hero.Id);
        var answers = ContentPackCreationTests.Answers(plan, hero, c => c.Key == "example-stored-ward" ? new { key = c.Key, selected = new[] { "athletics" } } : null);
        await ContentPackCreationTests.ApplyAsync(s.Player, hero.Id, new { classIndex = "fighter", hitPointsRolled = 6, subclassIndex = "champion", choices = answers });

        var es = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(hero.Id), "es");
        var ward = Choice(es, "example-stored-ward");
        Assert.Equal("Elección de guarda", ward.GetProperty("name").GetString());
        Assert.Equal("Atletismo", ward.GetProperty("selected")[0].GetProperty("name").GetString());

        var folk = await ContentPackCreationTests.OriginDraftAsync(s, "example-stored-folk", null, "fighter", 1);
        using var save = new HttpRequestMessage(HttpMethod.Put, $"{ItemTestHelpers.Dnd5eCharacterUrl(folk.Id)}/origin-choices")
        {
            Content = JsonContent.Create(new { choices = new object[] { new { key = "race.skills.keen", selected = new[] { "athletics" } } } }),
        };
        save.Headers.TryAddWithoutValidation("Accept-Language", "es");
        var saved = await s.Player.Client.SendAsync(save);
        Assert.True(saved.StatusCode == HttpStatusCode.OK, await saved.Content.ReadAsStringAsync());
        var en = Choice(await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(folk.Id), null), "race.skills.keen");
        Assert.Equal("Skills (race)", en.GetProperty("name").GetString());
        Assert.Equal("Athletics", en.GetProperty("selected")[0].GetProperty("name").GetString());
        var spanish = Choice(await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(folk.Id), "es"), "race.skills.keen");
        Assert.Equal("Atletismo", spanish.GetProperty("selected")[0].GetProperty("name").GetString());
        var race = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, "/api/v1/systems/dnd5e/catalog/races/example-stored-folk", "es");
        Assert.Equal("Atletismo", race.GetProperty("choices").GetProperty("skills")[0].GetProperty("from")[0].GetProperty("name").GetString());
        var originPlan = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, $"{ItemTestHelpers.Dnd5eCharacterUrl(folk.Id)}/origin-choices", "es");
        Assert.Equal("Atletismo", Choice(originPlan, "race.skills.keen").GetProperty("selected")[0].GetProperty("name").GetString());
    }

    [Fact]
    public async Task Sheet_skills_are_named_in_the_request_language()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 1, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 });
        string? Athletics(JsonElement detail) => detail.GetProperty("sheet").GetProperty("skills").EnumerateArray()
            .Single(k => k.GetProperty("index").GetString() == "athletics").GetProperty("name").GetString();
        Assert.Equal("Atletismo", Athletics(await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(hero.Id), "es")));
        Assert.Equal("Athletics", Athletics(await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(hero.Id), null)));
    }

    private static JsonElement Choice(JsonElement detail, string key) =>
        detail.GetProperty("choices").EnumerateArray().Single(c => c.GetProperty("key").GetString() == key);
}
