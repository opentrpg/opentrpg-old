using System.Net;
using System.Text.Json.Nodes;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class CreaturePackTests
{
    private const string UsageId = "menagerie-usage";

    private const string EmberNewt = "menagerie-usage-ember-newt";

    private static JsonObject Entry(string name, string usage) => new()
    {
        ["name"] = name,
        ["description"] = "Sample text.",
        ["usage"] = JsonNode.Parse(usage),
    };

    private static JsonObject UsagePack(JsonObject creature) => new()
    {
        ["formatVersion"] = 1,
        ["id"] = UsageId,
        ["name"] = "Sample Usage",
        ["version"] = "1.0.0",
        ["creatures"] = new JsonArray(creature),
    };

    private static JsonObject EmberNewtCreature()
    {
        var newt = Creature(EmberNewt, "Ember Newt", "beast", 0.5);
        newt["traits"] = new JsonArray(Entry("Stubborn Spark", """{ "max": 1, "recharge": "ShortRest" }"""));
        newt["actions"] = new JsonArray(
            Entry("Cinder Puff", """{ "rechargeRoll": { "dice": "1d6", "min": 5 } }"""),
            Entry("Glow", """{ "max": 3, "recharge": "Day" }"""),
            Entry("Warm Sleep", """{ "max": 1, "recharge": "LongRest" }"""));
        newt["legendaryActions"] = new JsonArray(Entry("Flare", """{ "rechargeRoll": { "dice": "d6", "min": 6 } }"""));
        return newt;
    }

    [Fact]
    public async Task Creature_usage_comes_back_on_traits_and_actions()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            if (!(await admin.GetStringAsync(PacksUrl)).Contains($"\"{UsageId}\"", StringComparison.Ordinal))
            {
                var response = await admin.PostAsync(PacksUrl, Json(UsagePack(EmberNewtCreature())));
                Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
            }
        }
        finally
        {
            ImportLock.Release();
        }

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(UsageId);
        var newt = await GetAsync<CreatureDto>(s.Player.Client, $"{CreaturesUrl}/{EmberNewt}");

        Assert.Equal(new CreatureUsageDto(1, "ShortRest", null), newt.Traits[0].Usage);
        Assert.Equal(
            [new CreatureUsageDto(null, null, new CreatureRechargeRollDto("1d6", 5)), new CreatureUsageDto(3, "Day", null), new CreatureUsageDto(1, "LongRest", null)],
            newt.Actions.Select(a => a.Usage));
        Assert.Equal(new CreatureUsageDto(null, null, new CreatureRechargeRollDto("1d6", 6)), newt.LegendaryActions[0].Usage);
    }

    private static JsonObject GearlingWithUsage()
    {
        var gearling = Creature(Gearling, "Gearling", "construct", 0.25);
        gearling["actions"]![0]!["usage"] = JsonNode.Parse("""{ "max": 2, "recharge": "LongRest" }""");
        return gearling;
    }

    [Fact]
    public async Task A_companion_attack_carries_the_usage_of_the_creature_action()
    {
        var s = await ScenarioAsync();
        var hero = await FamiliarWizardAsync(s);
        var added = await s.Dm.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/companions", new { beastIndex = Gearling, name = "Sample Cog" });
        Assert.True(added.StatusCode == HttpStatusCode.OK, await added.Content.ReadAsStringAsync());

        var detail = await s.Player.GetCharacterAsync(hero.Id);

        Assert.Equal(new CreatureUsageDto(2, "LongRest", null), detail.Companions.Single().Attacks.Single().Usage);
    }

    [Fact]
    public async Task Srd_creatures_carry_the_usage_of_the_dataset()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var spider = await GetAsync<CreatureDto>(s.Player.Client, $"{CreaturesUrl}/giant-spider");
        var boar = await GetAsync<CreatureDto>(s.Player.Client, $"{CreaturesUrl}/boar");

        Assert.Equal(new CreatureUsageDto(null, null, new CreatureRechargeRollDto("1d6", 5)), spider.Actions.Single(a => a.Name == "Web").Usage);
        Assert.Null(spider.Actions.Single(a => a.Name == "Bite").Usage);
        Assert.Equal(new CreatureUsageDto(1, "ShortRest", null), boar.Traits.Single(t => t.Name == "Relentless").Usage);
    }

    [Theory]
    [InlineData("""{ "rechargeRoll": { "dice": "1d6", "min": 5 }, "max": 1 }""", "creatures[0].actions[0].usage.max")]
    [InlineData("""{ "rechargeRoll": { "dice": "1d6", "min": 5 }, "recharge": "Day" }""", "creatures[0].actions[0].usage.recharge")]
    [InlineData("""{ "max": 2 }""", "creatures[0].actions[0].usage.recharge")]
    [InlineData("""{ "recharge": "Day" }""", "creatures[0].actions[0].usage.max")]
    [InlineData("""{ "max": 1, "recharge": "Custom" }""", "creatures[0].actions[0].usage.recharge")]
    [InlineData("""{ "max": 21, "recharge": "Day" }""", "creatures[0].actions[0].usage.max")]
    [InlineData("""{ "rechargeRoll": { "dice": "1d7", "min": 5 } }""", "creatures[0].actions[0].usage.rechargeRoll.dice")]
    [InlineData("""{ "rechargeRoll": { "dice": "1d6", "min": 7 } }""", "creatures[0].actions[0].usage.rechargeRoll.min")]
    [InlineData("""{ "rechargeRoll": { "dice": "1d6", "min": 1 } }""", "creatures[0].actions[0].usage.rechargeRoll.min")]
    public async Task Invalid_usage_shapes_fail_with_their_path(string usage, string path)
    {
        var admin = await factory.CreateAdminClientAsync();
        var creature = Creature("menagerie-wrong-newt", "Sample Newt", "beast", 1);
        creature["actions"] = new JsonArray(Entry("Puff", usage));
        var pack = new JsonObject { ["formatVersion"] = 1, ["id"] = "menagerie-wrong", ["name"] = "Wrong", ["version"] = "1.0.0", ["creatures"] = new JsonArray(creature) };

        var response = await admin.PostAsync(PacksUrl, Json(pack));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Contains(path, await response.Content.ReadAsStringAsync());
    }
}
