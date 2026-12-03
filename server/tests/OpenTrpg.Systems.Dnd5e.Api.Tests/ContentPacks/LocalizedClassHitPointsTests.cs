using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class LocalizedClassHitPointsTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Pack = """
        {"formatVersion":1,"system":"dnd5e","id":"example-lamp","name":"Example Lamp","version":"1.0.0",
         "classes":[{"index":"example-lamp-warden","name":"Lamp Warden","hitDie":10,"multiclassing":{},"description":["Wardens."],
           "localized":{"es":{"name":"Guardián del farol"}},
           "features":[{"index":"example-lamp-vigil","name":"Vigil","level":1,"description":["You stay awake."],
             "companion":{"creatures":{"filter":{"types":["beast"],"maxChallengeRating":0.25}},"stats":{"hitPoints":"self:hp+owner:classLevel"}}}]}],
         "spells":[{"index":"example-lamp-glow","name":"Lamp Glow","level":0,"school":"evocation","castingTime":"1 action",
           "range":"30 feet","duration":"Instantaneous","classes":["example-lamp-warden"],"description":["A glow."]}],
         "races":[{"index":"example-lamp-folk","name":"Lamp Folk","speed":30,"size":"Medium","languages":["Common"],
           "choices":{"cantrip":{"choose":1,"spellList":"example-lamp-warden"}}}]}
        """;

    [Fact]
    public async Task Hit_point_parts_name_a_pack_class_in_the_request_language()
    {
        var s = await ScenarioAsync();
        var hero = await ContentPackCreationTests.DraftAsync(s, "example-lamp-warden", 2, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 });

        Assert.StartsWith("Guardián del farol 2", await HitPointsPartAsync(s, hero.Id, "es"));
        Assert.StartsWith("Lamp Warden 2", await HitPointsPartAsync(s, hero.Id, null));
    }

    [Fact]
    public async Task Companion_parts_name_a_pack_class_in_the_request_language()
    {
        var s = await ScenarioAsync();
        var hero = await ContentPackCreationTests.DraftAsync(s, "example-lamp-warden", 2, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 });
        var chosen = await s.Player.Client.PutAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/companion", new { beastIndex = "wolf", name = "Ash" });
        Assert.True(chosen.StatusCode == HttpStatusCode.OK, await chosen.Content.ReadAsStringAsync());

        Assert.Contains("Guardián del farol", await CompanionPartAsync(s, hero.Id, "es"));
        Assert.Contains("Lamp Warden", await CompanionPartAsync(s, hero.Id, null));
    }

    [Fact]
    public async Task Origin_cantrip_note_names_a_pack_class_list_in_the_request_language()
    {
        var s = await ScenarioAsync();
        var folk = await ContentPackCreationTests.OriginDraftAsync(s, "example-lamp-folk", null, "fighter", 1);
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(folk.Id)}/origin-choices";
        Assert.Equal("De la lista de Guardián del farol; siempre preparado.", Note(await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, url, "es")));
        Assert.Equal("From the Lamp Warden list; always prepared.", Note(await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, url, null)));
    }

    [Fact]
    public async Task Rest_hit_dice_errors_name_a_pack_class_in_the_request_language()
    {
        var s = await ScenarioAsync();
        var hero = await ContentPackCreationTests.DraftAsync(s, "example-lamp-warden", 2, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 });
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/rest/short";
        var body = new { hitDice = new Dictionary<string, int> { ["example-lamp-warden"] = 3 } };
        var spanish = await LocalizedChoiceErrorsTests.ErrorAsync(s.Dm, HttpMethod.Post, url, body, "es");
        Assert.True(spanish.Contains("Guardián del farol", StringComparison.Ordinal), spanish);
        Assert.Contains("Lamp Warden", await LocalizedChoiceErrorsTests.ErrorAsync(s.Dm, HttpMethod.Post, url, body, null));
    }

    private static string? Note(System.Text.Json.JsonElement plan) =>
        plan.GetProperty("choices").EnumerateArray().Single(c => c.GetProperty("key").GetString() == "race.cantrip").GetProperty("note").GetString();

    private static async Task<string> CompanionPartAsync(CampaignScenario s, Guid id, string? language)
    {
        var detail = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(id), language);
        return detail.GetProperty("companion").GetProperty("breakdowns").GetProperty("hitPointsMax").GetProperty("parts")[1].GetProperty("label").GetString()!;
    }

    private async Task<CampaignScenario> ScenarioAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = JsonNode.Parse(Pack)!;
        pack["classes"]![0]!["levels"] = new JsonArray(Enumerable.Range(1, 20).Select(l => (JsonNode)new JsonObject { ["level"] = l }).ToArray());
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(pack.ToJsonString(), Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("example-lamp");
        return s;
    }

    private static async Task<string> HitPointsPartAsync(CampaignScenario s, Guid id, string? language)
    {
        var detail = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(id), language);
        return detail.GetProperty("sheet").GetProperty("breakdowns").GetProperty("hitPointsMax").GetProperty("parts")[0].GetProperty("label").GetString()!;
    }
}
