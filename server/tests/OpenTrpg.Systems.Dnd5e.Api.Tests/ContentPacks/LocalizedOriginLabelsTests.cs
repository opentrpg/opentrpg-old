using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedOriginLabelsTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-swift","name":"Example Swift","version":"1.0.0",
         "races":[{"index":"example-swift-folk","name":"Swift Folk","speed":30,"size":"Medium","languages":["Common"],
           "localized":{"es":{"name":"Pueblo veloz"}},
           "subraces":[{"index":"example-swift-runner","name":"Runner","speed":35,"localized":{"es":{"name":"Corredor"}}}]}]}
        """;

    [Fact]
    public async Task Srd_race_and_subrace_labels_use_the_race_name_in_the_request_language()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await HeroAsync(s, new { raceIndex = "dwarf", subraceIndex = "hill-dwarf" });

        var spanish = (await SheetAsync(s.Player, hero, "es")).GetProperty("sheet");
        Assert.Equal("Enano", Text(spanish, "sizeSource"));
        var english = (await SheetAsync(s.Player, hero, null)).GetProperty("sheet");
        Assert.Equal("Dwarf", Text(english, "sizeSource"));
    }

    [Fact]
    public async Task Subrace_speed_labels_use_the_subrace_name_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-swift");
        var hero = await HeroAsync(s, new { raceIndex = "example-swift-folk", subraceIndex = "example-swift-runner" });

        var spanish = (await SheetAsync(s.Player, hero, "es")).GetProperty("sheet");
        Assert.Equal("Pueblo veloz", Text(spanish, "sizeSource"));
        Assert.Contains(Parts(spanish, "speed"), p => (Text(p, "label"), p.GetProperty("value").GetInt32()) == ("Corredor", 5));
        var english = (await SheetAsync(s.Player, hero, null)).GetProperty("sheet");
        Assert.Contains(Parts(english, "speed"), p => (Text(p, "label"), p.GetProperty("value").GetInt32()) == ("Runner", 5));
    }

    private static async Task<Guid> HeroAsync(CampaignScenario s, object origin)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", level = 1 } },
            baseAbilities = new { str = 15, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 },
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var race = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", origin);
        Assert.True(race.StatusCode == HttpStatusCode.OK, await race.Content.ReadAsStringAsync());
        return hero.Id;
    }

    private static IEnumerable<JsonElement> Parts(JsonElement sheet, string key) =>
        sheet.GetProperty("breakdowns").GetProperty(key).GetProperty("parts").EnumerateArray();

    private static string? Text(JsonElement element, string name) =>
        element.TryGetProperty(name, out var value) && value.ValueKind == JsonValueKind.String ? value.GetString() : null;

    private static async Task<JsonElement> SheetAsync(SignedInUser actor, Guid id, string? acceptLanguage)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, ItemTestHelpers.CharacterUrl(id));
        if (acceptLanguage is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", acceptLanguage);
        }

        var response = await actor.Client.SendAsync(request);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return await response.Content.ReadFromJsonAsync<JsonElement>();
    }
}
