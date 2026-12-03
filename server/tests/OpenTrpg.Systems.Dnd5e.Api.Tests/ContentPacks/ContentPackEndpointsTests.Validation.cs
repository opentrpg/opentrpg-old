using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ContentPackEndpointsTests
{
    [Fact]
    public async Task Invalid_packs_are_rejected_with_every_error_and_its_path()
    {
        var admin = await factory.CreateAdminClientAsync();
        var invalid = """
            {
              "formatVersion": 1,
              "id": "reinos-erroneos",
              "name": "Reinos Erróneos",
              "version": "1.0.0",
              "classes": [ { "extends": "artificer", "subclasses": [] } ],
              "items": [
                { "index": "reinos-erroneos-anillo", "name": "Anillo", "category": "Ring", "modifiers": [ { "kind": "Bogus", "value": 1 } ] }
              ],
              "spells": [
                { "index": "luz", "name": "", "level": 12, "school": "pyromancy", "castingTime": "1 action", "range": "Self", "duration": "1 minute", "classes": ["fighter"], "subclasses": ["no-such-subclass"], "category": "magic" }
              ],
              "backgrounds": [ { "index": "reinos-erroneos-a", "name": "A", "choices": { "skills": [{ "key": "base", "fixed": ["cooking"] }, { "key": "base", "choose": 0 }], "tools": [{ "key": "kit", "choose": 3, "from": ["navigators-tools"], "fromCategory": { "category": "Tool" } }], "languages": [{ "key": "musica", "choose": 1, "fromCategory": { "category": "Tool" } }] } }, { "index": "reinos-erroneos-a", "name": "B" } ]
            }
            """;

        var response = await admin.PostAsync(PacksUrl, new StringContent(invalid, Encoding.UTF8, "application/json"));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var errors = await ReadErrorsAsync(response);
        Assert.Contains(errors, e => e.StartsWith("classes[0].extends: The class 'artificer' does not exist", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("items[0].category: Unknown category", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("items[0].modifiers[0].kind: Unknown modifier type", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("spells[0].index: Must start with \"reinos-erroneos-\"", StringComparison.Ordinal));
        Assert.Contains("spells[0].name: Required field.", errors);
        Assert.Contains("spells[0].level: Must be between 0 and 9.", errors);
        Assert.Contains(errors, e => e.StartsWith("spells[0].school: Unknown school", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("spells[0].subclasses[0]: The subclass 'no-such-subclass'", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("spells[0].category: Unknown category", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("backgrounds[0].choices.skills[0].fixed[0]: The skill 'cooking'", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("backgrounds[0].choices.skills[1].key: Repeated key", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("backgrounds[0].choices.skills[1]: The group needs", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("backgrounds[0].choices.tools[0].fromCategory: Use \"from\" or \"fromCategory\"", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("backgrounds[0].choices.tools[0].choose: Cannot exceed", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("backgrounds[0].choices.languages[0].fromCategory: \"fromCategory\" is only allowed", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("backgrounds[1].index: Duplicate index 'reinos-erroneos-a'", StringComparison.Ordinal));
        Assert.DoesNotContain(await GetAsync<List<ContentPackDto>>(admin, PacksUrl), p => p.Id == "reinos-erroneos");

        var typo = """{ "formatVersion": 1, "id": "reinos-erratas", "name": "Erratas", "version": "1", "items": [ { "index": "reinos-erratas-x", "name": "X", "category": "Other", "damgeDice": "1d4" } ] }""";
        var typoErrors = await ReadErrorsAsync(await admin.PostAsync(PacksUrl, new StringContent(typo, Encoding.UTF8, "application/json")));
        Assert.Equal(["items[0].damgeDice: Unknown property (check the name)."], typoErrors);

        var collision = """{ "formatVersion": 1, "id": "potion", "name": "Pociones", "version": "1", "items": [ { "index": "potion-of-healing", "name": "Copia", "category": "Consumable" } ] }""";
        var collisionErrors = await ReadErrorsAsync(await admin.PostAsync(PacksUrl, new StringContent(collision, Encoding.UTF8, "application/json")));
        Assert.Equal(["items[0].index: The index 'potion-of-healing' already exists in another source (srd)."], collisionErrors);

        var reserved = await ReadErrorsAsync(await admin.PostAsync(PacksUrl, new StringContent("""{ "id": "srd", "name": "X", "version": "1" }""", Encoding.UTF8, "application/json")));
        Assert.Contains(reserved, e => e.StartsWith("id: ", StringComparison.Ordinal));
        var broken = await ReadErrorsAsync(await admin.PostAsync(PacksUrl, new StringContent("""{ "id": """, Encoding.UTF8, "application/json")));
        Assert.Contains("Invalid JSON", Assert.Single(broken));

        using var form = new MultipartFormDataContent { { new StringContent("x"), "other" } };
        Assert.Equal(["file: The content pack file is missing."], await ReadErrorsAsync(await admin.PostAsync(PacksUrl, form)));
    }

    [Fact]
    public async Task Only_admins_manage_content_packs()
    {
        var user = await factory.CreateSignedInUserAsync("Jugador");

        Assert.Equal(HttpStatusCode.Forbidden, (await user.Client.GetAsync(PacksUrl)).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await user.Client.PostAsync(PacksUrl, new StringContent(Example("reinos-ejemplo-x"), Encoding.UTF8, "application/json"))).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await user.Client.DeleteAsync($"{PacksUrl}/{ExampleId}")).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await factory.CreateClient().GetAsync(PacksUrl)).StatusCode);

        Assert.Equal(HttpStatusCode.OK, (await user.Client.GetAsync("/api/v1/systems/dnd5e/catalog/sources")).StatusCode);
    }

    [Fact]
    public async Task Reimporting_the_srd_keeps_the_packs()
    {
        const string id = "reinos-ejemplo-srd";
        var admin = await factory.CreateAdminClientAsync();
        await ImportAsync(admin, Example(id));
        Guid itemId = default;
        await factory.WithDbAsync(async db =>
        {
            itemId = (await db.ItemTemplates.SingleAsync(x => x.Source == id)).Id;

            await db.ContentPacks.Where(x => x.Id == Dnd5eCatalogSources.Srd).ExecuteDeleteAsync();
        });

        using (var scope = factory.Services.CreateScope())
        {
            Assert.True(await scope.ServiceProvider.GetRequiredService<IDnd5eCatalogSystem>().ImportBasePackAsync());
        }

        var fighter = await GetAsync<ClassDetailDto>(admin, "/api/v1/systems/dnd5e/catalog/classes/fighter");
        Assert.Contains(fighter.Subclasses, x => x.Index == $"{id}-centinela" && x.Levels.Single().Features.Single().Name == "Vigilia");
        Assert.Contains(fighter.Subclasses, x => x.Index == "champion");
        await factory.WithDbAsync(async db =>
        {
            Assert.Equal(12, await db.Set<ClassDefinition>().CountAsync());
            Assert.Equal(12, await db.Set<SubclassDefinition>().CountAsync(x => x.Source == Dnd5eCatalogSources.Srd));
            Assert.Equal(319, await db.Set<SpellDefinition>().CountAsync(x => x.Source == Dnd5eCatalogSources.Srd));
            Assert.Equal(itemId, (await db.ItemTemplates.SingleAsync(x => x.Source == id)).Id);
            Assert.True(await db.Set<SpellDefinition>().AnyAsync(x => x.Source == id));
            Assert.True(await db.Set<RaceDefinition>().AnyAsync(x => x.Source == id));
            Assert.True(await db.Set<SubraceDefinition>().AnyAsync(x => x.Source == id));
            Assert.Equal(2, await db.Set<TraitDefinition>().CountAsync(x => x.Source == id));
            Assert.True(await db.Set<BackgroundDefinition>().AnyAsync(x => x.Source == id));
            Assert.True(await db.ContentPacks.AnyAsync(x => x.Id == id && !x.IsBase));
        });
    }

    [Fact]
    public async Task Pack_spells_take_their_category_or_derive_it()
    {
        var admin = await factory.CreateAdminClientAsync();
        const string pack = """
            {
              "formatVersion": 1, "id": "reinos-categorias", "name": "Categorías", "version": "1",
              "spells": [
                { "index": "reinos-categorias-lobo", "name": "Lobo de bruma", "level": 2, "school": "conjuration", "castingTime": "1 action", "range": "30 feet", "duration": "1 hour", "classes": ["druid"], "category": "summoning" },
                { "index": "reinos-categorias-red", "name": "Red de raíces", "level": 1, "school": "conjuration", "castingTime": "1 action", "range": "60 feet", "duration": "1 minute", "classes": ["druid"], "dcAbility": "str" },
                { "index": "reinos-categorias-mapa", "name": "Mapa estelar", "level": 1, "school": "divination", "castingTime": "1 minute", "range": "Self", "duration": "1 hour", "classes": ["druid"] }
              ]
            }
            """;

        await ImportAsync(admin, pack);

        foreach (var (index, category) in new[] { ("lobo", "Summoning"), ("red", "Control"), ("mapa", "Utility") })
        {
            var spell = await GetAsync<SpellDetailDto>(admin, $"/api/v1/systems/dnd5e/catalog/spells/reinos-categorias-{index}");
            Assert.Equal((index, category), (index, spell.Category));
        }
    }

    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string ExampleId = "reinos-ejemplo";

    private static string Example(string id) =>
        File.ReadAllText(Path.Combine(AppContext.BaseDirectory, "Fixtures", "content-pack-example.json"))
            .Replace(ExampleId, id, StringComparison.Ordinal);

    private static async Task<ContentPackImportResultDto> ImportAsync(HttpClient admin, string json)
    {
        using var form = new MultipartFormDataContent();
        var file = new StringContent(json, Encoding.UTF8);
        file.Headers.ContentType = new MediaTypeHeaderValue("application/json");
        form.Add(file, "file", "pack.json");

        var response = await admin.PostAsync(PacksUrl, form);
        Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<ContentPackImportResultDto>())!;
    }

    private static async Task<T> GetAsync<T>(HttpClient client, string url)
    {
        var response = await client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, $"{url}: {response.StatusCode} {await response.Content.ReadAsStringAsync()}");
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }

    private static async Task<List<string>> ReadErrorsAsync(HttpResponseMessage response)
    {
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = await response.ReadProblemAsync();
        Assert.Equal("The content pack is not valid.", problem.GetProperty("title").GetString());
        return problem.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }
}
