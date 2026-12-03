using System.Net;
using System.Text;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedCampaignPacksTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-shelf","name":"Example Shelf","version":"1.0.0",
         "localized":{"es":{"name":"Estante de ejemplo"}},
         "feats":[{"index":"example-shelf-book","name":"Shelf Book","description":["A book."]}]}
        """;

    private const string Needy = """
        {"formatVersion":1,"system":"dnd5e","id":"example-shelf-needy","name":"Needy Shelf","version":"1.0.0","requires":["example-shelf"],
         "localized":{"es":{"name":"Estante exigente"}},
         "feats":[{"index":"example-shelf-needy-book","name":"Needy Book","description":["A book."]}]}
        """;

    [Fact]
    public async Task Campaign_packs_and_their_errors_use_pack_names_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        foreach (var pack in new[] { Pack, Needy })
        {
            var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(pack, Encoding.UTF8, "application/json"));
            Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        }

        var s = await factory.CreateCampaignScenarioAsync();
        var url = $"{s.Url}/content-packs";
        var es = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Dm, url, "es");
        Assert.Contains(es.EnumerateArray(), p => p.GetProperty("name").GetString() == "Estante de ejemplo");
        var en = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Dm, url, null);
        Assert.Contains(en.EnumerateArray(), p => p.GetProperty("name").GetString() == "Example Shelf");

        var body = new { packIds = new[] { "example-shelf-needy" } };
        var error = await LocalizedChoiceErrorsTests.ErrorAsync(s.Dm, HttpMethod.Put, url, body, "es");
        Assert.Contains("Estante exigente", error);
        Assert.Contains("Estante de ejemplo", error);
    }
}
