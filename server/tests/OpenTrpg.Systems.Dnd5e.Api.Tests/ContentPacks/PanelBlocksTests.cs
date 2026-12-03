using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class PanelBlocksTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    private const string Pack = "panel-bloques";
    private const string Penitent = $"{Pack}-penitente";

    [Fact]
    public async Task Blocks_resolve_in_panel_order_and_run_through_the_class_action()
    {
        var (s, hero) = await HeroAsync(1);
        var rows = Assert.Single(hero.Combat.Panels).Rows;
        Assert.Equal(["mark", "vigil", "fervor", "cast", "omen", "vow", "creed"], rows.Select(r => r.Id));
        var early = rows.Single(r => r.Id == "cast");
        Assert.Equal((0, 2), (early.Levels!.Count, early.FromLevel));

        await LevelAsync(s, hero.Id, 2);
        var cast = Rows(await s.Player.GetCharacterAsync(hero.Id)).Single(r => r.Id == "cast");
        Assert.Equal([(1, 5)], cast.Levels!.Select(l => (l.Level, l.HitPoints)));
        Assert.Equal(((int?)null, 2), (cast.FromLevel, cast.Uses!.Max));
        var paid = await RunAsync(s.Player, hero.Id, new { classIndex = Penitent, row = "cast", @params = new { slotLevel = 1 } });
        Assert.Equal(("hitPointCast", 5), (paid.Results[0].Kind, paid.Results[0].Value));
        Assert.Equal(1, Rows(paid.Character).Single(r => r.Id == "cast").Uses!.Used);
        await FailsAsync(s.Player, hero.Id, new { classIndex = Penitent, row = "cast", @params = new { slotLevel = 2 } });

        var vowed = await RunAsync(s.Player, hero.Id, new { classIndex = Penitent, row = "vow", @params = new { value = 3 } });
        Assert.Equal(["boxes", "heal"], vowed.Results.Select(r => r.Kind));
        Assert.Equal(1, Rows(vowed.Character).Single(r => r.Id == "vow").Uses!.Used);
        var spent = await RunAsync(s.Player, hero.Id, new { classIndex = Penitent, row = "fervor" });
        Assert.Equal(1, Rows(spent.Character).Single(r => r.Id == "fervor").Uses!.Used);

        await FailsAsync(s.Player, hero.Id, new { classIndex = Penitent, row = "mark" });
        var marked = await RunAsync(s.Player, hero.Id, new { classIndex = Penitent, row = "mark", @params = new { name = "Ogre" } });
        Assert.Equal((true, "Ogre"), (Rows(marked.Character)[0].Active, Rows(marked.Character)[0].TargetName));
        var removed = await RunAsync(s.Player, hero.Id, new { classIndex = Penitent, row = "mark", @params = new { end = true } });
        Assert.Equal((false, (string?)null), (Rows(removed.Character)[0].Active, Rows(removed.Character)[0].TargetName));

        var omen = hero.Resources.Single(r => r.Key == $"{Pack}-omen");
        var recorded = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/resources/{omen.Id}/rolls", new { values = new[] { 20, 16 } });
        Assert.True(recorded.IsSuccessStatusCode, await recorded.Content.ReadAsStringAsync());
        var used = await RunAsync(s.Player, hero.Id, new { classIndex = Penitent, row = "omen", @params = new { value = 16 } });
        var stored = Rows(used.Character).Single(r => r.Id == "omen");
        Assert.Equal([20], stored.Rolls!);
        Assert.Equal((false, "d20"), (stored.RollsPending, stored.Die));
        await FailsAsync(s.Player, hero.Id, new { classIndex = Penitent, row = "omen", @params = new { value = 16 } });
    }

    [Fact]
    public async Task A_state_that_ends_on_the_turn_ends_when_the_turn_passes()
    {
        var (s, hero) = await HeroAsync(1);
        var on = await RunAsync(s.Player, hero.Id, new { classIndex = Penitent, row = "vigil" });
        var vigil = Rows(on.Character)[1];
        Assert.Equal((true, "turn"), (vigil.Active, vigil.Effects![0].EndsOn));

        var encounter = $"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/encounter";
        await s.Dm.Client.PostAsJsonAsync($"{encounter}/combatants", new { characterId = hero.Id, initiative = 20 });
        await s.Dm.Client.PostAsJsonAsync($"{encounter}/combatants", new { creatureIndex = "wolf", initiative = 5 });
        var next = await s.Dm.Client.PostAsJsonAsync($"{encounter}/turn", new { direction = "next" });
        Assert.True(next.IsSuccessStatusCode, await next.Content.ReadAsStringAsync());

        Assert.False(Rows(await s.Player.GetCharacterAsync(hero.Id))[1].Active);
    }

    private static IReadOnlyList<PanelRowDto> Rows(CharacterDetailDto character) => Assert.Single(character.Combat.Panels).Rows;

    private async Task<(CampaignScenario Scenario, CharacterDetailDto Hero)> HeroAsync(int level)
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(BuildPack().ToJsonString(), Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(Pack);
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Penitente");
        await LevelAsync(s, hero.Id, level);
        var activate = await s.Dm.ActivateAsync(hero.Id);
        Assert.True(activate.StatusCode == HttpStatusCode.OK, await activate.Content.ReadAsStringAsync());
        return (s, (await activate.Content.ReadFromJsonAsync<CharacterDetailDto>())!);
    }

    private static async Task LevelAsync(CampaignScenario s, Guid id, int level)
    {
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new
        {
            classes = new[] { new { classIndex = Penitent, level } },
            baseAbilities = new { str = 10, dex = 12, con = 14, @int = 10, wis = 16, cha = 8 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
    }

    private static async Task<PanelActionResultDto> RunAsync(SignedInUser actor, Guid id, object body)
    {
        var response = await actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/class-actions", body);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<PanelActionResultDto>())!;
    }

    private static async Task FailsAsync(SignedInUser actor, Guid id, object body) =>
        Assert.Equal(HttpStatusCode.BadRequest, (await actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/class-actions", body)).StatusCode);

    private static JsonObject BuildPack()
    {
        JsonObject Resource(string key, int max, string recharge) => new() { ["key"] = $"{Pack}-{key}", ["name"] = key, ["max"] = max, ["recharge"] = recharge };
        var omen = Resource("omen", 2, "LongRest");
        omen["rollOnRest"] = new JsonObject { ["dice"] = "d20", ["count"] = 2, ["rest"] = "long" };
        var penitent = CreationPack.Class("penitente", "Penitent", 8, new JsonObject
        {
            ["spellcasting"] = new JsonObject
            {
                ["ability"] = "wis", ["progression"] = "hitPoints", ["preparation"] = "prepared", ["preparedFormula"] = "mod:wis+halfClassLevel",
                ["maxSpellLevel"] = new JsonObject { ["2"] = 1, ["5"] = 2 }, ["usesResource"] = $"{Pack}-prayers", ["hitPointCost"] = new JsonArray(5, 10),
            },
            ["spellList"] = new JsonArray(new JsonObject { ["class"] = "cleric" }),
            ["resources"] = new JsonArray(Resource("prayers", 2, "LongRest"), Resource("vow", 2, "ShortRest"), Resource("fervor", 12, "LongRest"), omen),
            ["panel"] = JsonNode.Parse($$"""
                [
                  { "id": "creed", "kind": "note", "text": "Creed" },
                  { "id": "omen", "kind": "storedRolls", "feature": "{{Pack}}-omen", "resource": "{{Pack}}-omen" },
                  { "id": "vow", "kind": "boxes", "resource": "{{Pack}}-vow", "label": "Vow", "effects": [{ "kind": "heal", "expr": "1d4", "target": "self" }] },
                  { "id": "fervor", "kind": "counter", "feature": "{{Pack}}-fervor", "resource": "{{Pack}}-fervor" },
                  { "id": "cast", "kind": "hitPointCast", "feature": "{{Pack}}-casting" },
                  { "id": "mark", "kind": "target", "label": "Mark", "key": "marked", "icon": "target" },
                  { "id": "vigil", "kind": "state", "label": "Vigil", "key": "vigil", "endsOn": "turn" }
                ]
                """),
        });
        var pack = new JsonObject
        {
            ["formatVersion"] = 1, ["system"] = "dnd5e", ["id"] = CreationPack.Id, ["name"] = "Panel blocks", ["version"] = "1.0.0",
            ["classes"] = new JsonArray(penitent),
        };
        return CreationPack.Renamed(pack, Pack);
    }
}
