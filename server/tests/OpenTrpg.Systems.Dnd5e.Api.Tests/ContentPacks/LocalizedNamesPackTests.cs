using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

/// <summary>Own database: the pack gives Spanish names to its class, subclass, race, subrace, item and condition.</summary>
public sealed class LocalizedNamesPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

/// <summary>
/// Phase 41 (ADR 0013): the optional <c>localizedNames</c> of a content pack is validated (language code, one line of
/// at most 100 characters), travels in the catalog next to the original name and is found by the item search, as are
/// the glossary indexes the app sends with a search in Spanish. A fictitious pack.
/// </summary>
public class LocalizedNamesPackTests(LocalizedNamesPackApiFactory factory) : IClassFixture<LocalizedNamesPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string CatalogUrl = "/api/v1/systems/dnd5e/catalog";

    private static JsonObject Pack(string id = "nombres-ejemplo")
    {
        var pack = JsonNode.Parse($$"""
        {
          "formatVersion": 3,
          "system": "dnd5e",
          "id": "{{id}}",
          "name": "Nombres de Ejemplo",
          "version": "1.0.0",
          "classes": [
            {
              "index": "{{id}}-gloomwarden", "name": "Gloomwarden", "hitDie": 10,
              "localizedNames": { "es": "Guardián lúgubre" },
              "features": [{ "index": "{{id}}-vigil", "name": "Vigil", "level": 1 }],
              "subclasses": [
                { "index": "{{id}}-ashen", "name": "Ashen Oath", "localizedNames": { "es": "Juramento ceniciento" },
                  "description": ["Texto de ejemplo."] }
              ]
            }
          ],
          "races": [
            { "index": "{{id}}-mossling", "name": "Mossling", "speed": 25, "size": "Small",
              "localizedNames": { "es": "Musguito", "pt-BR": "Musgueiro" },
              "subraces": [{ "index": "{{id}}-deep-mossling", "name": "Deep Mossling", "localizedNames": { "es": "Musguito hondo" } }] }
          ],
          "items": [
            { "index": "{{id}}-gloomblade", "name": "Gloomblade", "category": "Weapon", "subcategory": "Martial Melee",
              "damageDice": "1d8", "damageType": "Slashing", "localizedNames": { "es": "Hoja lúgubre" } }
          ],
          "conditions": [
            { "index": "{{id}}-dazzled", "name": "Dazzled", "localizedNames": { "es": "Deslumbrado" },
              "description": ["Texto de ejemplo."] }
          ]
        }
        """)!.AsObject();
        pack["classes"]![0]!["levels"] = new JsonArray(Enumerable.Range(1, 20).Select(l => (JsonNode)new JsonObject { ["level"] = l }).ToArray());
        return pack;
    }

    private async Task ImportAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        if ((await admin.GetStringAsync(PacksUrl)).Contains("nombres-ejemplo", StringComparison.Ordinal))
        {
            return;
        }

        var import = await admin.PostAsync(PacksUrl, Json(Pack()));
        Assert.True(import.StatusCode == HttpStatusCode.Created, await import.Content.ReadAsStringAsync());
    }

    [Fact]
    public async Task The_catalog_carries_the_localized_names_next_to_the_original_ones()
    {
        await ImportAsync();
        var admin = await factory.CreateAdminClientAsync();

        var classes = await GetAsync(admin, $"{CatalogUrl}/classes");
        var gloom = classes.EnumerateArray().Single(c => c.GetProperty("index").GetString() == "nombres-ejemplo-gloomwarden");
        Assert.Equal(("Gloomwarden", "Guardián lúgubre"), (gloom.GetProperty("name").GetString(), Es(gloom)));
        var fighter = classes.EnumerateArray().Single(c => c.GetProperty("index").GetString() == "fighter");
        Assert.True(fighter.GetProperty("localizedNames").ValueKind == JsonValueKind.Null);

        var detail = await GetAsync(admin, $"{CatalogUrl}/classes/nombres-ejemplo-gloomwarden");
        Assert.Equal("Guardián lúgubre", Es(detail));
        Assert.Equal("Juramento ceniciento", Es(detail.GetProperty("subclasses")[0]));

        var races = await GetAsync(admin, $"{CatalogUrl}/races");
        var moss = races.EnumerateArray().Single(r => r.GetProperty("index").GetString() == "nombres-ejemplo-mossling");
        Assert.Equal(("Musguito", "Musgueiro"), (Es(moss), moss.GetProperty("localizedNames").GetProperty("pt-BR").GetString()));
        var race = await GetAsync(admin, $"{CatalogUrl}/races/nombres-ejemplo-mossling");
        Assert.Equal(("Mossling", "Musguito"), (race.GetProperty("name").GetString(), Es(race)));
        Assert.Equal("Musguito hondo", Es(race.GetProperty("subraces")[0]));

        var conditions = await GetAsync(admin, $"{CatalogUrl}/conditions");
        var dazzled = conditions.EnumerateArray().Single(c => c.GetProperty("index").GetString() == "nombres-ejemplo-dazzled");
        Assert.Equal(("Dazzled", "Deslumbrado"), (dazzled.GetProperty("name").GetString(), Es(dazzled)));

        var items = await GetAsync(admin, $"{CatalogUrl}/items?search=gloomblade");
        var blade = Assert.Single(items.GetProperty("items").EnumerateArray());
        Assert.Equal("Hoja lúgubre", Es(blade));
        var itemDetail = await GetAsync(admin, $"{CatalogUrl}/items/{blade.GetProperty("id").GetString()}");
        Assert.Equal(("Gloomblade", "Hoja lúgubre"), (itemDetail.GetProperty("name").GetString(), Es(itemDetail)));
    }

    [Fact]
    public async Task The_item_search_finds_by_the_localized_name_and_by_the_glossary_indexes()
    {
        await ImportAsync();
        var admin = await factory.CreateAdminClientAsync();

        // The localized name of the pack ("Hoja lúgubre").
        var localized = await IndexesAsync(admin, $"{CatalogUrl}/items?search={Uri.EscapeDataString("hoja lúgubre")}");
        Assert.Contains("nombres-ejemplo-gloomblade", localized);

        // "espada larga" finds nothing by name; with the glossary index the app sends, the SRD longsword.
        Assert.DoesNotContain("longsword", await IndexesAsync(admin, $"{CatalogUrl}/items?search=espada%20larga"));
        var glossary = await IndexesAsync(admin, $"{CatalogUrl}/items?search=espada%20larga&alsoIndexes=longsword");
        Assert.Equal(["longsword"], glossary);
        Assert.Contains("longsword", await IndexesAsync(admin, $"{CatalogUrl}/items?search=longsword"));

        // Short terms do not hit the language codes of the JSON.
        Assert.DoesNotContain("nombres-ejemplo-gloomblade", await IndexesAsync(admin, $"{CatalogUrl}/items?search=es"));
    }

    [Theory]
    [InlineData("classes", 0)]
    [InlineData("races", 0)]
    [InlineData("items", 0)]
    [InlineData("conditions", 0)]
    public async Task A_localized_name_longer_than_100_characters_on_two_lines_or_with_a_bad_language_is_rejected(string section, int index)
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Pack($"nombres-largo-{section}");
        var element = pack[section]![index]!;

        element["localizedNames"] = new JsonObject { ["es"] = new string('a', 101) };
        var errors = await ImportErrorsAsync(admin, pack);
        Assert.Contains(errors, e => e.Contains(".localizedNames.es:", StringComparison.Ordinal) && e.Contains("100", StringComparison.Ordinal));

        element["localizedNames"] = new JsonObject { ["es"] = "Primera línea\nSegunda línea" };
        errors = await ImportErrorsAsync(admin, pack);
        Assert.Contains(errors, e => e.Contains(".localizedNames.es:", StringComparison.Ordinal) && e.Contains("una sola línea", StringComparison.Ordinal));

        element["localizedNames"] = new JsonObject { ["español"] = "Nombre" };
        errors = await ImportErrorsAsync(admin, pack);
        Assert.Contains(errors, e => e.Contains(".localizedNames.español:", StringComparison.Ordinal) && e.Contains("idioma", StringComparison.Ordinal));
    }

    [Fact]
    public async Task A_class_that_extends_another_cannot_rename_it()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Pack("nombres-amplia");
        pack["classes"] = new JsonArray(new JsonObject
        {
            ["extends"] = "fighter",
            ["localizedNames"] = new JsonObject { ["es"] = "Luchador" },
        });

        var errors = await ImportErrorsAsync(admin, pack);
        Assert.Contains(errors, e => e.Contains("classes[0].localizedNames:", StringComparison.Ordinal) && e.Contains("extends", StringComparison.Ordinal));
    }

    private static string? Es(JsonElement element) => element.GetProperty("localizedNames").GetProperty("es").GetString();

    private static async Task<List<string?>> IndexesAsync(HttpClient client, string url) =>
        (await GetAsync(client, url)).GetProperty("items").EnumerateArray().Select(i => i.GetProperty("index").GetString()).ToList();

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task<List<string>> ImportErrorsAsync(HttpClient admin, JsonNode pack)
    {
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        using var document = JsonDocument.Parse(body);
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static async Task<JsonElement> GetAsync(HttpClient client, string url)
    {
        var response = await client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return await response.Content.ReadFromJsonAsync<JsonElement>();
    }
}
