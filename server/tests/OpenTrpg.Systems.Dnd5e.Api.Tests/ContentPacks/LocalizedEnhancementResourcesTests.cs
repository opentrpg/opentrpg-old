using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedEnhancementResourcesTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Coupling = "example-tinker-coupling";

    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-tinker","name":"Example Tinker","version":"1.0.0",
         "classes":[{"extends":"fighter","subclasses":[{"index":"example-tinker-path","name":"Tinker Path","description":["Tinkers."],
           "levels":[{"level":3,"features":[{"index":"example-tinker-shop","name":"Workshop","description":["You tinker."],"localized":{"es":{"name":"Taller"}},
             "itemEnhancement":{"optionSets":["example-tinker-upgrades"],"maxPerItemByLevel":{"3":1}}}]}]}]}],
         "optionSets":[{"setId":"example-tinker-upgrades","name":"Upgrades","options":[
           {"index":"example-tinker-coupling","name":"Coupling","description":["A coupling."],"localized":{"es":{"name":"Acople"}},
            "itemEffects":{"appliesTo":["weapon"],"attackBonus":1,"uses":{"max":1,"recharge":"ShortRest"}}}]}]}
        """;

    [Fact]
    public async Task Enhancement_resources_use_the_option_name_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-tinker");
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 3, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 }, "example-tinker-path");
        var sword = await s.Dm.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync("Longsword"), quantity = 1 });
        var enhanced = await s.Player.Client.PutAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/items/{sword.Id}/enhancements", new { options = new[] { Coupling } });
        Assert.True(enhanced.StatusCode == HttpStatusCode.OK, await enhanced.Content.ReadAsStringAsync());

        Assert.Equal(("Acople", "Acople"), await ResourceAsync(s.Player, hero.Id, "es"));
        Assert.Equal(("Coupling", "Coupling"), await ResourceAsync(s.Player, hero.Id, null));
        var spanish = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(hero.Id), "es");
        Assert.Contains("\"Acople (Longsword)\"", spanish.GetRawText(), StringComparison.Ordinal);
    }

    [Fact]
    public async Task Enhancement_feature_and_errors_use_names_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-tinker");
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 3, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 }, "example-tinker-path");

        var es = (await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(hero.Id), "es")).GetProperty("itemEnhancementFeature");
        Assert.Equal("Taller", es.GetProperty("featureName").GetString());
        Assert.Equal("Acople", es.GetProperty("options")[0].GetProperty("name").GetString());
        var en = (await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(hero.Id), null)).GetProperty("itemEnhancementFeature");
        Assert.Equal("Workshop", en.GetProperty("featureName").GetString());

        var armor = await s.Dm.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync("Leather Armor"), quantity = 1 });
        using var put = new HttpRequestMessage(HttpMethod.Put, $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/items/{armor.Id}/enhancements")
        {
            Content = JsonContent.Create(new { options = new[] { Coupling } }),
        };
        put.Headers.TryAddWithoutValidation("Accept-Language", "es");
        var refused = await s.Player.Client.SendAsync(put);
        var text = await refused.Content.ReadAsStringAsync();
        Assert.True(refused.StatusCode == HttpStatusCode.BadRequest, text);
        Assert.Contains("Acople", text);
    }

    private static async Task<(string? Name, string? Source)> ResourceAsync(SignedInUser actor, Guid id, string? acceptLanguage)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, ItemTestHelpers.CharacterUrl(id));
        if (acceptLanguage is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", acceptLanguage);
        }

        var response = await actor.Client.SendAsync(request);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        var resource = (await response.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("resources").EnumerateArray()
            .Single(r => r.GetProperty("sourceIndex").GetString() == Coupling);
        return (resource.GetProperty("name").GetString(), resource.GetProperty("source").GetString());
    }
}
