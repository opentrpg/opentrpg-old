using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedSheetLabelsTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string Id = "example-lantern";

    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-lantern","name":"Example Lantern","version":"1.0.0",
         "classes":[{"index":"example-lantern-keeper","name":"Lantern Keeper","hitDie":8,"multiclassing":{},"description":["Keepers carry lanterns."],
           "localized":{"es":{"name":"Guardián del farol"}},
           "resources":[{"key":"example-lantern-oil","name":"Oil","max":2,"recharge":"LongRest"}],
           "features":[{"index":"example-lantern-glow","name":"Steady Glow","level":1,"description":["You react fast."],
             "modifiers":[{"kind":"InitiativeBonus","value":1}],
             "counters":[{"key":"example-lantern-heat","name":"Heat","max":"10","sources":[{"on":"DamageTaken"}],
               "thresholds":[{"at":5,"label":"Warm","modifiers":[{"kind":"DamageResistance","target":"fire"}],"localized":{"es":{"label":"Templado"}}},
                             {"at":8,"modifiers":[{"kind":"DamageResistance","target":"cold"}]}],
               "localized":{"es":{"name":"Calor"}}}],
             "localized":{"es":{"name":"Brillo constante"}}}]}]}
        """;

    [Fact]
    public async Task Feature_labels_of_the_sheet_use_the_feature_name_in_the_request_language()
    {
        var (s, id) = await HeroAsync();

        var spanish = await SheetAsync(s.Player, id, "es");
        Assert.Contains(Parts(spanish, "initiative"), p => Text(p, "label") == "Brillo constante (nivel 1)");

        var english = await SheetAsync(s.Player, id, null);
        Assert.Contains(Parts(english, "initiative"), p => Text(p, "label") == "Steady Glow (level 1)");
    }

    [Fact]
    public async Task Class_resource_labels_use_the_class_name_in_the_request_language()
    {
        var (s, id) = await HeroAsync();

        var spanish = await SheetAsync(s.Player, id, "es");
        Assert.Contains(spanish.GetProperty("resources").EnumerateArray(), r => (Text(r, "key"), Text(r, "source")) == ("example-lantern-oil", "Guardián del farol"));

        var english = await SheetAsync(s.Player, id, null);
        Assert.Contains(english.GetProperty("resources").EnumerateArray(), r => (Text(r, "key"), Text(r, "source")) == ("example-lantern-oil", "Lantern Keeper"));
    }

    [Fact]
    public async Task Counter_row_labels_use_the_counter_and_row_names_in_the_request_language()
    {
        var (s, id) = await HeroAsync();
        var set = await s.Player.Client.PutAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/counters/example-lantern-heat", new { value = 9 });
        Assert.True(set.StatusCode == HttpStatusCode.OK, await set.Content.ReadAsStringAsync());

        var spanish = (await SheetAsync(s.Player, id, "es")).GetProperty("sheet").GetProperty("resistances").EnumerateArray().ToList();
        Assert.Contains(spanish, r => (Text(r, "damageType"), Text(r, "label")) == ("fire", "Calor: Templado"));
        Assert.Contains(spanish, r => (Text(r, "damageType"), Text(r, "label")) == ("cold", "Calor (8+)"));

        var english = (await SheetAsync(s.Player, id, null)).GetProperty("sheet").GetProperty("resistances").EnumerateArray().ToList();
        Assert.Contains(english, r => (Text(r, "damageType"), Text(r, "label")) == ("fire", "Heat: Warm"));
    }

    private async Task<(CampaignScenario Scenario, Guid Id)> HeroAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        var json = JsonNode.Parse(Pack)!.AsObject();
        json["classes"]![0]!["levels"] = new JsonArray(
            [.. Enumerable.Range(1, 20).Select(l => (JsonNode)new JsonObject { ["level"] = l })]);
        var import = await admin.PostAsync($"{PacksUrl}?confirm=true", new StringContent(json.ToJsonString(), Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(Id);
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Farol");
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "example-lantern-keeper", level = 1 } },
            baseAbilities = new { str = 10, dex = 14, con = 12, @int = 10, wis = 12, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var activate = await s.Dm.ActivateAsync(hero.Id);
        Assert.True(activate.StatusCode == HttpStatusCode.OK, await activate.Content.ReadAsStringAsync());
        return (s, hero.Id);
    }

    private static IEnumerable<JsonElement> Parts(JsonElement detail, string key) =>
        detail.GetProperty("sheet").GetProperty("breakdowns").GetProperty(key).GetProperty("parts").EnumerateArray();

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
