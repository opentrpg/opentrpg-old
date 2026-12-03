using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class LocalizedPackNestedTests
{
    [Fact]
    public async Task A_sheet_resolves_resources_counters_actions_panels_entities_and_companions()
    {
        await ImportedAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(LocalizedNestedPack.Id);
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Nido");
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            raceIndex = "nidus-folk",
            classes = new[] { new { classIndex = "nidus-keeper", level = 1 } },
            baseAbilities = new { str = 10, dex = 14, con = 12, @int = 10, wis = 14, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());

        var spanish = await SheetAsync(s.Player, hero.Id, "es");
        var resources = spanish.GetProperty("resources").EnumerateArray().ToDictionary(r => Text(r, "key")!);
        Assert.Equal(("Chispas", "Sparks", "Al alba"), (Text(resources["nidus-sparks"], "name"), Text(resources["nidus-sparks"], "originalName"), Text(resources["nidus-sparks"], "rechargeText")));
        Assert.Equal(("Resplandor", "Glow"), (Text(resources["nidus-glow"], "name"), Text(resources["nidus-glow"], "originalName")));
        var combat = spanish.GetProperty("combat");
        var heat = combat.GetProperty("counters")[0];
        Assert.Equal(("Calor", "Heat", "Templado"), (Text(heat, "name"), Text(heat, "originalName"), Text(heat.GetProperty("thresholds")[0], "label")));
        var vent = combat.GetProperty("counterActions")[0];
        Assert.Equal(("Desahogo", "Vent"), (Text(vent, "name"), Text(vent, "originalName")));
        var rows = combat.GetProperty("panels")[0].GetProperty("rows").EnumerateArray().ToDictionary(r => Text(r, "id")!);
        Assert.Equal(("Vigila.", "Guardia"), (Text(rows["nidus-watch"], "text"), rows["nidus-watch"].GetProperty("valueLabels").GetProperty("v").GetString()));
        Assert.Equal(("Destello", "Tirada de brillo"), (Text(rows["nidus-flare"], "label"), Text(rows["nidus-flare"].GetProperty("effects")[0], "label")));
        var shape = spanish.GetProperty("entityGrants")[0];
        Assert.Equal(("Forma de polilla", "Moth Shape"), (Text(shape, "name"), Text(shape, "originalName")));
        var friend = spanish.GetProperty("companionFeature");
        Assert.Equal("Te sigue.", Text(friend.GetProperty("features")[0], "text"));
        var glow = friend.GetProperty("archetypes")[0];
        Assert.Equal(("Brillo", "Glow", "Brilla."), (Text(glow, "name"), Text(glow, "originalName"), Text(glow.GetProperty("features")[0], "text")));

        var english = await SheetAsync(s.Player, hero.Id, null);
        Assert.Equal("Sparks", Text(english.GetProperty("resources").EnumerateArray().Single(r => Text(r, "key") == "nidus-sparks"), "name"));
        Assert.Equal("Heat", Text(english.GetProperty("combat").GetProperty("counters")[0], "name"));
        Assert.Equal("Moth Shape", Text(english.GetProperty("entityGrants")[0], "name"));
    }

    private static async Task<JsonElement> SheetAsync(SignedInUser actor, Guid id, string? acceptLanguage)
    {
        var detail = await GetAsync(actor.Client, ItemTestHelpers.CharacterUrl(id), acceptLanguage);
        return detail.TryGetProperty("system", out var system) ? system : detail;
    }
}
