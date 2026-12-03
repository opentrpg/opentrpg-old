using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class LocalizedPackNestedTests(LocalizedPackApiFactory factory) : IClassFixture<LocalizedPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string CatalogUrl = "/api/v1/systems/dnd5e/catalog";

    [Fact]
    public async Task Nested_catalog_texts_answer_in_the_request_language_with_their_original_names()
    {
        var admin = await ImportedAsync();
        async Task<JsonElement> Get(string path) => await GetAsync(admin, $"{CatalogUrl}/{path}", "es");

        var keeper = await Get("classes/nidus-keeper");
        var sparks = keeper.GetProperty("resources")[0];
        Assert.Equal(("Chispas", "Sparks", "Al alba"), (Text(sparks, "name"), Text(sparks, "originalName"), Text(sparks, "rechargeText")));
        var panel = keeper.GetProperty("panel");
        Assert.Equal(("Vigila.", "Guardia"), (Text(panel[0], "text"), panel[0].GetProperty("labels").GetProperty("v").GetString()));
        Assert.Equal(("Destello", "Tirada de brillo"), (Text(panel[1], "label"), Text(panel[1].GetProperty("effects")[0], "label")));
        var choice = keeper.GetProperty("startingEquipment").GetProperty("choices")[0];
        Assert.Equal(("Elige una herramienta", "Un bastón"), (Text(choice, "description"), Text(choice.GetProperty("options")[0], "label")));
        var pouch = choice.GetProperty("options")[1].GetProperty("items")[0];
        Assert.Equal(("Bolsa del nido", "Nest Pouch"), (Text(pouch, "name"), Text(pouch, "originalName")));

        var moth = await Get("creatures/nidus-moth");
        var dust = moth.GetProperty("actions")[0];
        Assert.Equal(("Polvo", "Dust", "Suelta polvo."), (Text(dust, "name"), Text(dust, "originalName"), Text(dust, "description")));
        Assert.False(dust.TryGetProperty("localized", out _));
        Assert.Equal(("Ninguno", "9 m"), (Text(moth, "languages"), moth.GetProperty("senses").GetProperty("darkvision").GetString()));

        var staff = (await Get("items?search=nest")).GetProperty("items").EnumerateArray().Single(i => Text(i, "index") == "nidus-staff");
        var modes = (await Get($"items/{Text(staff, "id")}")).GetProperty("system").GetProperty("modes");
        Assert.Equal(("Punta", "Tip"), (Text(modes[0], "name"), Text(modes[0], "originalName")));
        Assert.Equal(("Butt", null), (Text(modes[1], "name"), Text(modes[1], "originalName")));

        var watcher = (await Get("backgrounds")).EnumerateArray().Single(b => Text(b, "index") == "nidus-watcher");
        Assert.Equal("Vigilo el cielo.", Text(watcher.GetProperty("personality").GetProperty("traits")[0], "text"));
        var omens = watcher.GetProperty("optionalTables")[0];
        Assert.Equal(("Augurios", "Omens"), (Text(omens, "name"), Text(omens, "originalName")));
    }

    [Fact]
    public async Task Without_a_matching_language_nested_texts_keep_their_originals()
    {
        var admin = await ImportedAsync();

        var keeper = await GetAsync(admin, $"{CatalogUrl}/classes/nidus-keeper", "fr");
        var sparks = keeper.GetProperty("resources")[0];
        Assert.Equal(("Sparks", null), (Text(sparks, "name"), Text(sparks, "originalName")));
        Assert.Equal("Flare", Text(keeper.GetProperty("panel")[1], "label"));
        var dust = (await GetAsync(admin, $"{CatalogUrl}/creatures/nidus-moth", null)).GetProperty("actions")[0];
        Assert.Equal(("Dust", false), (Text(dust, "name"), dust.TryGetProperty("originalName", out _)));
    }

    private static string? Text(JsonElement element, string name) =>
        element.TryGetProperty(name, out var value) && value.ValueKind == JsonValueKind.String ? value.GetString() : null;

    private async Task<HttpClient> ImportedAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        if (!(await admin.GetStringAsync(PacksUrl)).Contains($"\"{LocalizedNestedPack.Id}\"", StringComparison.Ordinal))
        {
            var import = await admin.PostAsync(PacksUrl, Json(LocalizedNestedPack.Build()));
            Assert.True(import.StatusCode == HttpStatusCode.Created, await import.Content.ReadAsStringAsync());
        }

        return admin;
    }

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task<JsonElement> GetAsync(HttpClient client, string url, string? acceptLanguage)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, url);
        if (acceptLanguage is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", acceptLanguage);
        }

        var response = await client.SendAsync(request);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return await response.Content.ReadFromJsonAsync<JsonElement>();
    }
}
