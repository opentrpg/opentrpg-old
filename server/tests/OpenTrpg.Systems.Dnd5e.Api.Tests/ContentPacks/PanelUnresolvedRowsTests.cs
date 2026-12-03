using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class PanelUnresolvedRowsTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    private const string Pack = "example-hexes";
    private const string Hexer = $"{Pack}-hexer";

    [Fact]
    public async Task Rows_of_options_the_character_did_not_pick_and_dice_not_reached_yet_are_left_out()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(BuildPack().ToJsonString(), Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(Pack);
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Hexer");

        Assert.Equal(["curse", "curse-die", "hex-note"], await RowIdsAsync(s, hero.Id, 1));
        Assert.Equal(["curse", "curse-die", "late-die", "hex-note"], await RowIdsAsync(s, hero.Id, 3));
    }

    private static async Task<IReadOnlyList<string>> RowIdsAsync(CampaignScenario s, Guid id, int level)
    {
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new
        {
            classes = new[] { new { classIndex = Hexer, level } },
            baseAbilities = new { str = 10, dex = 12, con = 14, @int = 10, wis = 10, cha = 16 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var character = (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        return [.. Assert.Single(character.Combat.Panels).Rows.Select(r => r.Id)];
    }

    private static JsonObject BuildPack()
    {
        var curse = new JsonObject { ["key"] = $"{Pack}-curse", ["name"] = "Curse", ["max"] = 2, ["recharge"] = "LongRest", ["dice"] = "1d6" };
        var blight = new JsonObject { ["key"] = $"{Pack}-blight", ["name"] = "Blight", ["max"] = 1, ["recharge"] = "LongRest", ["dice"] = "1d8" };
        var hexer = CreationPack.Class("hexer", "Hexer", 8, new JsonObject
        {
            ["resources"] = new JsonArray(curse),
            ["panel"] = JsonNode.Parse($$"""
                [
                  { "id": "curse", "kind": "counter", "feature": "{{Pack}}-curse", "resource": "{{Pack}}-curse" },
                  { "id": "curse-die", "kind": "die", "feature": "{{Pack}}-curse", "resource": "{{Pack}}-curse" },
                  { "id": "blight", "kind": "boxes", "feature": "{{Pack}}-blight", "resource": "{{Pack}}-blight" },
                  { "id": "blight-die", "kind": "die", "feature": "{{Pack}}-blight", "resource": "{{Pack}}-blight" },
                  { "id": "blight-strike", "kind": "action", "label": "Blight strike", "cost": { "resource": "{{Pack}}-blight", "amount": 1 } },
                  { "id": "late-die", "kind": "die", "feature": "{{Pack}}-curse", "byLevel": { "3": "d4" } },
                  { "id": "hex-note", "kind": "note", "text": "Hexes" }
                ]
                """),
        });
        var pack = new JsonObject
        {
            ["formatVersion"] = 1, ["system"] = "dnd5e", ["id"] = CreationPack.Id, ["name"] = "Hexes", ["version"] = "1.0.0",
            ["classes"] = new JsonArray(hexer),
            ["optionSets"] = new JsonArray(new JsonObject
            {
                ["setId"] = CreationPack.I("hexes"), ["name"] = "Hexes",
                ["options"] = new JsonArray(new JsonObject { ["index"] = CreationPack.I("blight"), ["name"] = "Blight", ["resource"] = blight }),
            }),
        };
        return CreationPack.Renamed(pack, Pack);
    }
}
