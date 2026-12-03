using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class SlotTriggersPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public class SlotTriggersPackTests(SlotTriggersPackApiFactory factory) : IClassFixture<SlotTriggersPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string Subclass = "sample-spark";

    private const string Triggers = """
        [{"when":{"slotSpent":{"minLevel":2}},
          "effects":[{"kind":"RollTable","table":"sample-spark-surge-table","expr":"1d20","compare":{"op":"<=","value":"1"}},
                     {"kind":"RestoreResource","resource":"sample-spark-tides"}]}]
        """;

    private static JsonObject Pack(string triggers) => JsonNode.Parse($$$"""
        {"formatVersion":1,"id":"sample","name":"Sample Spark","version":"1.0.0",
         "classes":[{"extends":"sorcerer","subclasses":[{"index":"{{{Subclass}}}","name":"Sample Spark","description":["Sample text."],
           "levels":[{"level":1,"features":[
             {"index":"sample-spark-surge","name":"Sample Surge","description":["Sample text."],"triggers":{{{triggers}}}},
             {"index":"sample-spark-tides","name":"Sample Tides","description":["Sample text."],
              "resource":{"key":"sample-spark-tides","name":"Sample Tides","max":1,"recharge":"LongRest","playerRestore":true}},
             {"index":"sample-spark-glow","name":"Sample Glow","description":["Sample text."],
              "resource":{"key":"sample-spark-glow","name":"Sample Glow","max":1,"recharge":"LongRest"}}]}]}]}],
         "rollTables":[{"key":"sample-spark-surge-table","name":"Sample Surge Table","dice":"d4","subclassIndex":"{{{Subclass}}}",
           "entries":[{"from":1,"to":4,"text":"Sample effect."}]}]}
        """)!.AsObject();

    [Fact]
    public async Task A_slot_spent_trigger_reaches_the_sheet_and_only_player_restore_resources_are_restored_by_the_player()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync($"{PacksUrl}?confirm=true", Json(Pack(Triggers)));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Spark");
        var detail = await PatchAsync(s, hero.Id);

        var trigger = Assert.Single(detail.Sheet.Triggers);
        Assert.Equal(("Sample Surge (level 1)", "slotSpent", 2, null, null), (trigger.Source, trigger.Event, trigger.MinSlotLevel, trigger.Roll, trigger.Against));
        Assert.Equal("you spend a spell slot of level 2 or higher", trigger.WhenText);
        var table = trigger.Effects[0];
        Assert.Equal(("RollTable", "sample-spark-surge-table", "1d20", 1, 20, "<=", 1), (table.Kind, table.Table, table.Expr, table.Min, table.Max, table.CompareOp, table.CompareValue));
        var restore = trigger.Effects[1];
        Assert.Equal(("RestoreResource", "sample-spark-tides", 1, "Recover 1 use(s) of Sample Tides"), (restore.Kind, restore.Resource, restore.Amount, restore.Text));

        var tides = Assert.Single(detail.Resources, r => r.Key == "sample-spark-tides");
        var glow = Assert.Single(detail.Resources, r => r.Key == "sample-spark-glow");
        Assert.Equal((true, false), (tides.PlayerRestore, glow.PlayerRestore));
        Assert.Equal(HttpStatusCode.OK, await SpendAndRestoreAsync(s.Player.Client, hero.Id, tides.Id));
        Assert.Equal(HttpStatusCode.Forbidden, await SpendAndRestoreAsync(s.Player.Client, hero.Id, glow.Id));
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/resources/{glow.Id}/restore", new { amount = 1 })).StatusCode);
    }

    [Theory]
    [InlineData("""{"slotSpent":{"minLevel":0}}""", """{"kind":"AutoFail"}""", "when.slotSpent")]
    [InlineData("""{"slotSpent":{"minLevel":10}}""", """{"kind":"AutoFail"}""", "when.slotSpent")]
    [InlineData("""{"all":[{"slotSpent":{"minLevel":1}},{"targetRoll":{"roll":"Save","against":"Spell","natural":{"max":1}}}]}""", """{"kind":"AutoFail"}""", "when: A trigger needs")]
    [InlineData("""{"slotSpent":{"minLevel":1}}""", """{"kind":"RollTable","table":"sample-spark-none"}""", "effects[0].table: The roll table")]
    [InlineData("""{"slotSpent":{"minLevel":1}}""", """{"kind":"RollTable"}""", "effects[0].table")]
    [InlineData("""{"slotSpent":{"minLevel":1}}""", """{"kind":"RollTable","table":"sample-spark-surge-table","expr":"1d20","compare":{"op":"~","value":"1"}}""", "effects[0].compare.op")]
    [InlineData("""{"slotSpent":{"minLevel":1}}""", """{"kind":"RollTable","table":"sample-spark-surge-table","compare":{"op":"<=","value":"1"}}""", "effects[0].compare")]
    [InlineData("""{"slotSpent":{"minLevel":1}}""", """{"kind":"RestoreResource","resource":"sample-spark-none"}""", "effects[0].resource: The resource")]
    [InlineData("""{"slotSpent":{"minLevel":1}}""", """{"kind":"RestoreResource","resource":"sample-spark-glow"}""", "effects[0].resource: The resource 'sample-spark-glow' does not have")]
    [InlineData("""{"slotSpent":{"minLevel":1}}""", """{"kind":"RestoreResource","resource":"sample-spark-tides","amount":21}""", "effects[0].amount")]
    [InlineData("""{"slotSpent":{"minLevel":1}}""", """{"kind":"AutoFail","table":"sample-spark-surge-table"}""", "effects[0].table: Only RollTable takes table.")]
    public async Task Invalid_slot_triggers_are_reported_with_their_path(string when, string effect, string path)
    {
        var admin = await factory.CreateAdminClientAsync();

        var response = await admin.PostAsync(PacksUrl, Json(Pack($$"""[{"when":{{when}},"effects":[{{effect}}]}]""")));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Contains($"features[0].triggers[0].{path}", await response.Content.ReadAsStringAsync());
    }

    private static async Task<HttpStatusCode> SpendAndRestoreAsync(HttpClient client, Guid id, Guid resourceId)
    {
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/resources/{resourceId}";
        Assert.Equal(HttpStatusCode.OK, (await client.PostAsJsonAsync($"{url}/spend", new { amount = 1 })).StatusCode);
        return (await client.PostAsJsonAsync($"{url}/restore", new { amount = 1 })).StatusCode;
    }

    private static StringContent Json(JsonObject pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task<CharacterDetailDto> PatchAsync(CampaignScenario s, Guid id)
    {
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new
        {
            classes = new[] { new { classIndex = "sorcerer", subclassIndex = Subclass, level = 3 } },
            baseAbilities = new { str = 8, dex = 14, con = 14, @int = 10, wis = 10, cha = 16 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
