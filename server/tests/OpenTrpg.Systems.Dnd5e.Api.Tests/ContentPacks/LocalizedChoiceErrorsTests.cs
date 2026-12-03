using System.Net;
using System.Net.Http.Json;
using System.Text;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedChoiceErrorsTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-errs","name":"Example Errors","version":"1.0.0",
         "races":[{"index":"example-errs-folk","name":"Errs Folk","speed":30,"size":"Medium","languages":["Common"],"choices":{"feats":{"choose":1}}}],
         "feats":[{"index":"example-errs-elven","name":"Errs Elven","description":["Elven."],"prerequisites":{"races":["elf"]},
           "localized":{"es":{"name":"Élfico de errores"}}}]}
        """;

    [Fact]
    public async Task Choice_errors_name_the_option_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-errs");

        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 3, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 }, "champion");
        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        var levelUp = new { classIndex = "fighter", hitPointsRolled = 6, choices = new object[] { new { key = "asi", selected = new { feat = "example-errs-elven" } } } };
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/level-up";
        Assert.Contains("Élfico de errores", await ErrorAsync(s.Player, HttpMethod.Post, url, levelUp, "es"));
        Assert.Contains("Errs Elven", await ErrorAsync(s.Player, HttpMethod.Post, url, levelUp, null));

        var folk = await ContentPackCreationTests.OriginDraftAsync(s, "example-errs-folk", null, "fighter", 1);
        var origin = new { choices = new object[] { new { key = "race.feat", selected = new { feat = "example-errs-elven" } } } };
        var originUrl = $"{ItemTestHelpers.Dnd5eCharacterUrl(folk.Id)}/origin-choices";
        Assert.Contains("Élfico de errores", await ErrorAsync(s.Player, HttpMethod.Put, originUrl, origin, "es"));
        Assert.Contains("Errs Elven", await ErrorAsync(s.Player, HttpMethod.Put, originUrl, origin, null));
    }

    internal static async Task<string> ErrorAsync(SignedInUser actor, HttpMethod method, string url, object body, string? acceptLanguage)
    {
        using var request = new HttpRequestMessage(method, url) { Content = JsonContent.Create(body) };
        if (acceptLanguage is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", acceptLanguage);
        }

        var response = await actor.Client.SendAsync(request);
        var text = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, text);
        return text;
    }
}
