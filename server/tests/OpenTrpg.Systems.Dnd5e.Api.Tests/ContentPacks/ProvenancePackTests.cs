using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class ProvenancePackTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string PackId = "origen-prueba";

    public static JsonObject Pack() => JsonNode.Parse("""
        {
          "$schema": "./content-pack.schema.json",
          "formatVersion": 1, "system": "dnd5e", "id": "origen-prueba", "name": "Origen de prueba", "version": "1.0.0",
          "edition": "Segunda", "releasedOn": "2026-03-14",
          "defaultProvenance": { "book": "Crónicas del Faro", "edition": "2" },
          "spells": [
            { "index": "origen-prueba-chispa", "name": "Chispa", "level": 0, "school": "evocation", "castingTime": "1 action", "range": "30 feet",
              "duration": "Instantaneous", "classes": ["wizard"], "provenance": { "page": "12" } },
            { "index": "origen-prueba-eco", "name": "Eco", "level": 1, "school": "illusion", "castingTime": "1 action", "range": "60 feet",
              "duration": "1 minute", "classes": ["wizard"], "provenance": { "book": "Anexo del Faro", "page": "iv" } }
          ],
          "conditions": [ { "index": "origen-prueba-aturdido", "name": "Aturdido por el faro", "description": ["Ve destellos."] } ]
        }
        """)!.AsObject();

    [Fact]
    public async Task Elements_inherit_the_default_provenance_and_packs_list_their_edition_and_release_date()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync(PacksUrl, Json(Pack()));
        Assert.True(import.StatusCode == HttpStatusCode.Created, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(PackId);

        var catalog = $"/api/v1/systems/dnd5e/catalog";
        var spark = await s.Player.Client.GetFromJsonAsync<SpellDetailDto>($"{catalog}/spells/origen-prueba-chispa?campaignId={s.CampaignId}");
        Assert.Equal(new CatalogProvenance("Crónicas del Faro", "2", "12"), spark!.Provenance);
        var echo = await s.Player.Client.GetFromJsonAsync<SpellDetailDto>($"{catalog}/spells/origen-prueba-eco?campaignId={s.CampaignId}");
        Assert.Equal(new CatalogProvenance("Anexo del Faro", "2", "iv"), echo!.Provenance);
        var conditions = await s.Player.Client.GetFromJsonAsync<List<ConditionDto>>($"{catalog}/conditions?campaignId={s.CampaignId}");
        Assert.Equal(new CatalogProvenance("Crónicas del Faro", "2", null), conditions!.Single(c => c.Index == "origen-prueba-aturdido").Provenance);
        Assert.Equal(new CatalogProvenance("System Reference Document 5.1", null, null), conditions!.Single(c => c.Index == "blinded").Provenance);

        var packs = await admin.GetFromJsonAsync<List<ContentPackDto>>(PacksUrl);
        var pack = packs!.Single(p => p.Id == PackId);
        Assert.Equal(("Segunda", new DateOnly(2026, 3, 14)), (pack.Edition, pack.ReleasedOn));
        Assert.Equal("5.1", packs!.Single(p => p.IsBase).Edition);
        var campaignPacks = await s.Player.Client.GetFromJsonAsync<List<CampaignContentPackDto>>($"{s.Url}/content-packs");
        Assert.Equal(("Segunda", new DateOnly(2026, 3, 14)), campaignPacks!.Where(p => p.Id == PackId).Select(p => (p.Edition, p.ReleasedOn)).Single());

        Assert.Equal(HttpStatusCode.NoContent, (await admin.DeleteAsync($"{PacksUrl}/{PackId}")).StatusCode);
    }

    [Fact]
    public async Task Invalid_provenance_and_release_dates_are_reported_with_their_path()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Pack();
        pack["id"] = "origen-malo";
        pack["releasedOn"] = "2026-02-30";
        pack["edition"] = new string('e', 41);
        pack["defaultProvenance"] = new JsonObject { ["book"] = new string('b', 201) };
        pack["spells"] = new JsonArray();
        pack["conditions"]![0]!["index"] = "origen-malo-aturdido";
        pack["conditions"]![0]!["provenance"] = new JsonObject { ["page"] = new string('9', 41), ["edition"] = "una\nlínea" };
        pack["races"] = JsonNode.Parse("""[ { "extends": "elf", "provenance": { "page": "3" } } ]""");

        var response = await admin.PostAsync(PacksUrl, Json(pack));

        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        using var document = JsonDocument.Parse(body);
        var errors = document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
        Assert.Contains("releasedOn: Invalid date; use YYYY-MM-DD.", errors);
        Assert.Contains("edition: Cannot exceed 40 characters.", errors);
        Assert.Contains("defaultProvenance.book: Cannot exceed 200 characters.", errors);
        Assert.Contains("conditions[0].provenance.page: Cannot exceed 40 characters.", errors);
        Assert.Contains("conditions[0].provenance.edition: Must be a single line.", errors);
        Assert.Contains(errors, e => e.StartsWith("races[0].provenance: ", StringComparison.Ordinal));
    }

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");
}
