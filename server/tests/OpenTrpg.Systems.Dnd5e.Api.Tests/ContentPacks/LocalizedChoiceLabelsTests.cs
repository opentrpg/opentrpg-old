using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedChoiceLabelsTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Id = "example-might";

    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-might","name":"Example Might","version":"1.0.0",
         "feats":[{"index":"example-might-feat","name":"Mighty Grip","description":["You grip hard."],
           "prerequisites":{"abilities":{"str":14}},"abilityIncrease":{"amount":1,"from":["str"]},
           "localized":{"es":{"name":"Agarre poderoso"}}}],
         "classes":[{"extends":"fighter","subclasses":[{"index":"example-might-blaze","name":"Blaze Knight","description":["Knights of fire."],
           "localized":{"es":{"name":"Caballero ígneo"}},
           "levels":[{"level":3,"grants":{"resistances":["fire"],"spellcastingAbility":"int",
             "spells":[{"index":"burning-hands","uses":{"max":1,"recharge":"LongRest"}}]}}]}]}],
         "races":[{"index":"example-might-folk","name":"Might Folk","speed":30,"size":"Medium","languages":["Common"],
           "traits":[{"index":"example-might-roar","name":"Roar","description":["You roar."],"localized":{"es":{"name":"Rugido"}},
             "resource":{"key":"example-might-roar","name":"Roar","max":1,"recharge":"LongRest","playerRestore":true},
             "triggers":[{"when":{"slotSpent":{"minLevel":1}},"effects":[{"kind":"RestoreResource","resource":"example-might-roar"}]}],
             "counters":[{"key":"example-might-rage","name":"Rage","max":"10","sources":[{"on":"DamageTaken"}],"thresholds":[{"at":5}]}]}]}]}
        """;

    [Fact]
    public async Task Feat_labels_use_the_feat_name_in_the_request_language_and_keep_excluding_its_own_increase()
    {
        var (s, id) = await FighterWithFeatAsync();

        var spanish = await SheetAsync(s.Player, id, "es");
        Assert.Contains(Parts(spanish, "ability.str"), p => Text(p, "label") == "Agarre poderoso (nivel 4)");
        var english = await SheetAsync(s.Player, id, null);
        Assert.Contains(Parts(english, "ability.str"), p => Text(p, "label") == "Mighty Grip (level 4)");

        var lowered = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new { baseAbilities = new { str = 13, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 } });
        Assert.Equal(HttpStatusCode.OK, lowered.StatusCode);
        foreach (var language in new[] { "es", "en" })
        {
            var invalid = (await SheetAsync(s.Player, id, language)).GetProperty("invalidChoices").EnumerateArray();
            Assert.Contains(invalid, i => Text(i, "replaceKey") == "replace.example-might-feat");
        }
    }

    [Fact]
    public async Task Subclass_grant_and_spellcasting_labels_use_the_subclass_name_in_the_request_language()
    {
        var s = await ScenarioAsync();
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 3, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 }, "example-might-blaze");

        var spanish = (await SheetAsync(s.Player, hero.Id, "es")).GetProperty("sheet");
        Assert.Contains(spanish.GetProperty("resistances").EnumerateArray(), r => (Text(r, "damageType"), Text(r, "label")) == ("fire", "Caballero ígneo (nivel 3)"));
        Assert.Contains(spanish.GetProperty("spellcasting").EnumerateArray(), c => Text(c, "name") == "Caballero ígneo");

        var english = (await SheetAsync(s.Player, hero.Id, null)).GetProperty("sheet");
        Assert.Contains(english.GetProperty("resistances").EnumerateArray(), r => (Text(r, "damageType"), Text(r, "label")) == ("fire", "Blaze Knight (level 3)"));
        Assert.Contains(english.GetProperty("spellcasting").EnumerateArray(), c => Text(c, "name") == "Blaze Knight");
    }

    [Fact]
    public async Task Trait_labels_use_the_trait_name_in_the_request_language()
    {
        var s = await ScenarioAsync();
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 1, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 });
        var race = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new { raceIndex = "example-might-folk" });
        Assert.True(race.StatusCode == HttpStatusCode.OK, await race.Content.ReadAsStringAsync());

        var spanish = await SheetAsync(s.Player, hero.Id, "es");
        Assert.Contains(spanish.GetProperty("resources").EnumerateArray(), r => Text(r, "source") == "Rugido (raza)");
        Assert.Contains(spanish.GetProperty("sheet").GetProperty("triggers").EnumerateArray(), t => Text(t, "source") == "Rugido");
        var english = await SheetAsync(s.Player, hero.Id, null);
        Assert.Contains(english.GetProperty("resources").EnumerateArray(), r => Text(r, "source") == "Roar (race)");
    }

    private async Task<CampaignScenario> ScenarioAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(Id);
        return s;
    }

    private async Task<(CampaignScenario Scenario, Guid Id)> FighterWithFeatAsync()
    {
        var s = await ScenarioAsync();
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 3, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 }, "champion");
        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        await ContentPackCreationTests.ApplyAsync(s.Player, hero.Id, new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[] { new { key = "asi", selected = new { feat = "example-might-feat" } } },
        });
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
