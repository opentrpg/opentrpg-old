using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class LocalizedPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class LocalizedPackTests(LocalizedPackApiFactory factory) : IClassFixture<LocalizedPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string CatalogUrl = "/api/v1/systems/dnd5e/catalog";

    [Theory]
    [InlineData("es")]
    [InlineData("es-AR,en;q=0.5")]
    public async Task Every_catalog_element_answers_in_the_request_language_with_its_original(string acceptLanguage)
    {
        var admin = await ImportedAsync();
        async Task<JsonElement> Get(string path) => await GetAsync(admin, $"{CatalogUrl}/{path}", acceptLanguage);

        var warden = Find(await Get("classes"), "lumen-warden");
        AssertTranslated(warden, "Guardián de luz", "Light Warden");
        var detail = await Get("classes/lumen-warden");
        AssertTranslated(detail, "Guardián de luz", "Light Warden");
        Assert.Equal("Los guardianes mantienen las lámparas.", detail.GetProperty("description")[0].GetString());
        AssertTranslated(detail.GetProperty("subclasses")[0], "Juramento del alba", "Dawn Oath");
        var vigil = await Get("features/lumen-vigil");
        AssertTranslated(vigil, "Vigilia", "Vigil");
        Assert.Equal("You stay awake.", vigil.GetProperty("description")[0].GetString());

        var race = await Get("races/lumen-mossling");
        AssertTranslated(race, "Musguito", "Mossling");
        Assert.Equal("Viven mucho.", race.GetProperty("age").GetString());
        AssertTranslated(race.GetProperty("subraces")[0], "Musguito hondo", "Deep Mossling");
        AssertTranslated(race.GetProperty("traits")[0], "Piel de musgo", "Moss Skin");
        AssertTranslated(Find(await Get("races"), "lumen-mossling"), "Musguito", "Mossling");

        var steady = await Get("options/lumen-steady");
        AssertTranslated(steady, "Mano firme", "Steady Hand");
        Assert.Equal(("Cuando apuntas", "When you aim"), (steady.GetProperty("trigger").GetString(), steady.GetProperty("original").GetProperty("trigger").GetString()));
        Assert.Equal("You gain focus.", steady.GetProperty("description")[0].GetString());
        var keeper = Find(await Get("backgrounds"), "lumen-keeper");
        AssertTranslated(keeper, "Farolero", "Lamp Keeper");
        Assert.Equal("Turno de noche", keeper.GetProperty("featureName").GetString());
        var spark = await Get("spells/lumen-spark");
        AssertTranslated(spark, "Chispa", "Spark");
        Assert.Equal("Salta una chispa.", spark.GetProperty("description")[0].GetString());
        AssertTranslated(Find((await Get("spells?search=spark")).GetProperty("items"), "lumen-spark"), "Chispa", "Spark");

        var lamp = Find((await Get("items?search=warden")).GetProperty("items"), "lumen-lamp");
        AssertTranslated(lamp, "Lámpara del guardián", "Warden Lamp");
        Assert.Equal("Lámpara", lamp.GetProperty("subcategory").GetString());
        AssertTranslated(await Get($"items/{lamp.GetProperty("id").GetString()}"), "Lámpara del guardián", "Warden Lamp");

        AssertTranslated(Find(await Get("conditions"), "lumen-dazzled"), "Deslumbrado", "Dazzled");
        var rule = await Get("rules/lumen-lamps");
        Assert.Equal(("Lámparas", "Lamps"), (rule.GetProperty("title").GetString(), rule.GetProperty("original").GetProperty("title").GetString()));
        Assert.Equal(["luz", "aceite"], rule.GetProperty("tags").EnumerateArray().Select(t => t.GetString()));
        Assert.Equal("Lamps burn oil.", rule.GetProperty("body")[0].GetString());
        AssertTranslated(Find(await Get("reference/languages"), "lumen-glimmer"), "Destello", "Glimmer");
        var moth = await Get("creatures/lumen-moth");
        AssertTranslated(moth, "Polilla de lámpara", "Lamp Moth");
        Assert.Equal("insecto", moth.GetProperty("subtype").GetString());
        AssertTranslated(Find(await Get("ability-score-methods"), "lumen-array"), "Serie de lámpara", "Lamp array");
        AssertTranslated(Find(await Get("hit-point-modes"), "lumen-average"), "Media de lámpara", "Lamp average");
        var flicker = (await Get("roll-tables?class=lumen-warden")).EnumerateArray().Single();
        Assert.Equal(("Parpadeo", "es"), (flicker.GetProperty("name").GetString(), flicker.GetProperty("language").GetString()));
        var source = (await Get("sources")).EnumerateArray().Single(s => s.GetProperty("id").GetString() == LocalizedPack.Id);
        AssertTranslated(source, "Muestra Lumen", "Lumen Sample");
    }

    [Fact]
    public async Task Without_a_matching_language_the_original_is_sent_without_original()
    {
        var admin = await ImportedAsync();
        foreach (var language in new[] { (string?)null, "fr", "en,es;q=0.9" })
        {
            var warden = Find(await GetAsync(admin, $"{CatalogUrl}/classes", language), "lumen-warden");
            Assert.Equal(("Light Warden", "en"), (warden.GetProperty("name").GetString(), warden.GetProperty("language").GetString()));
            Assert.Equal(JsonValueKind.Null, warden.GetProperty("original").ValueKind);
        }

        var fighter = Find(await GetAsync(admin, $"{CatalogUrl}/classes", "es"), "fighter");
        Assert.Equal(("en", JsonValueKind.Null), (fighter.GetProperty("language").GetString(), fighter.GetProperty("original").ValueKind));
        var moss = Find(await GetAsync(admin, $"{CatalogUrl}/races", "pt-BR"), "lumen-mossling");
        Assert.Equal(("Musgueiro", "pt-BR"), (moss.GetProperty("name").GetString(), moss.GetProperty("language").GetString()));
    }

    [Fact]
    public async Task A_pack_written_in_spanish_keeps_spanish_as_its_original()
    {
        var admin = await ImportedAsync();
        var import = await admin.PostAsync(PacksUrl, Json(LocalizedPack.SpanishOriginal()));
        Assert.True(import.IsSuccessStatusCode, await import.Content.ReadAsStringAsync());

        var english = Find(await GetAsync(admin, $"{CatalogUrl}/conditions", "en"), "sombra-velado");
        Assert.Equal(("Veiled", "en"), (english.GetProperty("name").GetString(), english.GetProperty("language").GetString()));
        var original = english.GetProperty("original");
        Assert.Equal(("es", "Velado"), (original.GetProperty("language").GetString(), original.GetProperty("name").GetString()));
        Assert.Equal("No te ven bien.", english.GetProperty("description")[0].GetString());

        foreach (var language in new[] { "es", "fr" })
        {
            var spanish = Find(await GetAsync(admin, $"{CatalogUrl}/conditions", language), "sombra-velado");
            Assert.Equal(("Velado", "es"), (spanish.GetProperty("name").GetString(), spanish.GetProperty("language").GetString()));
            Assert.Equal(JsonValueKind.Null, spanish.GetProperty("original").ValueKind);
        }
    }

    private static void AssertTranslated(JsonElement element, string name, string original)
    {
        Assert.Equal((name, "es"), (element.GetProperty("name").GetString(), element.GetProperty("language").GetString()));
        var source = element.GetProperty("original");
        Assert.Equal((original, "en"), (source.GetProperty("name").GetString(), source.GetProperty("language").GetString()));
    }

    private static JsonElement Find(JsonElement list, string index) =>
        list.EnumerateArray().Single(e => e.GetProperty(e.TryGetProperty("index", out _) ? "index" : "id").GetString() == index);

    private async Task<HttpClient> ImportedAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        if (!(await admin.GetStringAsync(PacksUrl)).Contains($"\"{LocalizedPack.Id}\"", StringComparison.Ordinal))
        {
            var import = await admin.PostAsync(PacksUrl, Json(LocalizedPack.Build()));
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
