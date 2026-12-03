using System.Net;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedPlannedOptionsTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-names","name":"Example Names","version":"1.0.0",
         "classes":[{"extends":"fighter","subclasses":[{"index":"example-names-guard","name":"Lamp Guard","description":["Guards."],
           "localized":{"es":{"name":"Guardia del farol"}}}]}],
         "spells":[{"index":"example-names-spark","name":"Names Spark","level":0,"school":"evocation","castingTime":"1 action",
           "range":"30 feet","duration":"Instantaneous","classes":["wizard"],"description":["A spark."],"localized":{"es":{"name":"Chispa de nombres"}}}],
         "races":[{"index":"example-names-folk","name":"Names Folk","speed":30,"size":"Medium","languages":["Common"],
           "choices":{"skills":[{"key":"keen","choose":1,"from":["athletics"]}],"cantrip":{"choose":1,"spellList":"wizard","from":["example-names-spark"]},
             "traitOptions":[{"key":"vein","name":"Vein","choose":1,"localized":{"es":{"name":"Veta"}},
               "options":[{"index":"example-names-ember","name":"Ember Vein","damageType":"fire","localized":{"es":{"name":"Veta de brasa"}}}]}]}}]}
        """;

    [Fact]
    public async Task Plan_options_without_a_definition_use_their_names_in_the_request_language()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-names");

        var hero = await ContentPackCreationTests.OriginDraftAsync(s, "example-names-folk", null, "fighter", 2);
        var origin = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/origin-choices";
        var es = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, origin, "es");
        var en = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, origin, null);
        Assert.Equal("Atletismo", OptionName(es, "race.skills.keen", "athletics"));
        Assert.Equal("Athletics", OptionName(en, "race.skills.keen", "athletics"));
        Assert.Equal("Chispa de nombres", OptionName(es, "race.cantrip", "example-names-spark"));
        Assert.Equal("Names Spark", OptionName(en, "race.cantrip", "example-names-spark"));
        Assert.Equal("Veta de brasa", OptionName(es, "race.trait.vein", "example-names-ember"));
        Assert.Equal("Veta", Choice(es, "race.trait.vein").GetProperty("name").GetString());
        Assert.Equal("Vein", Choice(en, "race.trait.vein").GetProperty("name").GetString());

        var fighter = await ContentPackCreationTests.DraftAsync(s, "fighter", 2, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 });
        await ContentPackCreationTests.GrantAsync(s, fighter.Id);
        var levelUp = $"{ItemTestHelpers.Dnd5eCharacterUrl(fighter.Id)}/level-up";
        Assert.Equal("Guardia del farol", OptionName(await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, levelUp, "es"), "subclass", "example-names-guard"));
        Assert.Equal("Lamp Guard", OptionName(await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, levelUp, null), "subclass", "example-names-guard"));
    }

    private static JsonElement Choice(JsonElement plan, string key) =>
        plan.GetProperty("choices").EnumerateArray().Single(c => c.GetProperty("key").GetString() == key);

    private static string? OptionName(JsonElement plan, string key, string index) =>
        Choice(plan, key).GetProperty("options").EnumerateArray().Single(o => o.GetProperty("index").GetString() == index).GetProperty("name").GetString();
}
