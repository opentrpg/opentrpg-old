using System.Net;
using System.Net.Http.Json;
using System.Text;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedTrackingErrorsTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-tally","name":"Example Tally","version":"1.0.0",
         "races":[{"index":"example-tally-folk","name":"Tally Folk","speed":30,"size":"Medium","languages":["Common"],
           "traits":[{"index":"example-tally-howl","name":"Howl","description":["You howl."],"localized":{"es":{"name":"Aullido"}},
             "resource":{"key":"example-tally-howl","name":"Howl","max":1,"recharge":"LongRest","playerRestore":true,"localized":{"es":{"name":"Aullido"}}},
             "counters":[{"key":"example-tally-rage","name":"Rage","max":"10","localized":{"es":{"name":"Furia"}},"sources":[{"on":"DamageTaken"}],"thresholds":[{"at":5}]}]}]}]}
        """;

    [Fact]
    public async Task Counter_and_resource_errors_name_them_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-tally");
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 1, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 });
        var race = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new { raceIndex = "example-tally-folk" });
        Assert.True(race.StatusCode == HttpStatusCode.OK, await race.Content.ReadAsStringAsync());

        var counter = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/counters/example-tally-rage";
        Assert.Contains("Furia", await ErrorAsync(s.Player, HttpMethod.Put, counter, new { value = 99 }, "es"));
        Assert.Contains("Rage", await ErrorAsync(s.Player, HttpMethod.Put, counter, new { value = 99 }, null));

        var detail = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(hero.Id), null);
        var id = detail.GetProperty("resources").EnumerateArray().Single(r => r.GetProperty("key").GetString() == "example-tally-howl").GetProperty("id").GetGuid();
        var restore = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/resources/{id}/restore";
        Assert.Contains("Aullido", await ErrorAsync(s.Dm, HttpMethod.Post, restore, new { amount = 1 }, "es"));
        Assert.Contains("Howl", await ErrorAsync(s.Dm, HttpMethod.Post, restore, new { amount = 1 }, null));
    }

    private static async Task<string> ErrorAsync(SignedInUser actor, HttpMethod method, string url, object body, string? acceptLanguage)
    {
        using var request = new HttpRequestMessage(method, url) { Content = JsonContent.Create(body) };
        if (acceptLanguage is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", acceptLanguage);
        }

        var response = await actor.Client.SendAsync(request);
        var text = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode is HttpStatusCode.BadRequest or HttpStatusCode.UnprocessableEntity or HttpStatusCode.Conflict, text);
        return text;
    }
}
