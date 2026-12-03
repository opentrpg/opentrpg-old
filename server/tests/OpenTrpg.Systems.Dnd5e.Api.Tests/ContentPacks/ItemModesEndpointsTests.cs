using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Items;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks.SheetRulesPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ItemModesEndpointsTests(SheetRulesPackApiFactory factory) : IClassFixture<SheetRulesPackApiFactory>
{
    private const string Mace = "Maza doble de ejemplo";

    [Fact]
    public async Task An_added_item_starts_in_its_default_mode_and_the_item_lists_its_modes()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, 14);
        var templateId = await s.Player.SrdItemIdAsync(Mace);

        var added = await s.Dm.AddItemAsync(hero, new { templateId, quantity = 1 });

        Assert.Equal("cabeza", added.System["activeMode"]!.GetValue<string>());
        Assert.Equal(["cabeza", "mango"], added.Effective.System["modes"]!.AsArray().Select(m => m!["key"]!.GetValue<string>()));
        var detail = await s.Player.Client.GetFromJsonAsync<JsonObject>($"/api/v1/systems/dnd5e/catalog/items/{templateId}");
        var system = detail!["system"]!;
        Assert.Equal(("cabeza", "None"), (system["defaultMode"]!.GetValue<string>(), system["switchCost"]!.GetValue<string>()));
        var handle = system["modes"]![1]!["weapon"]!;
        Assert.Equal(("1d4", 16), (handle["damage"]!["dice"]!.GetValue<string>(), handle["requires"]!["str"]!.GetValue<int>()));
        Assert.Null(system["alternate"]);
    }

    [Fact]
    public async Task A_player_switches_the_mode_without_approval_and_the_attack_follows_it()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, 14);
        var mace = await s.Dm.AddItemAsync(hero, new { templateId = await s.Player.SrdItemIdAsync(Mace), quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero, mace.Id, new { equipped = true })).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero)).StatusCode);

        var switched = await s.Player.PatchItemAsync(hero, mace.Id, new { system = new { activeMode = "mango" } });

        Assert.True(switched.StatusCode == HttpStatusCode.OK, await switched.Content.ReadAsStringAsync());
        var entry = (await switched.Content.ReadFromJsonAsync<CharacterItemDto>())!;
        Assert.Equal("mango", entry.System["activeMode"]!.GetValue<string>());
        var line = Assert.Single((await s.Player.GetCharacterAsync(hero)).Combat.Attacks, a => a.ItemId == mace.Id);
        Assert.Equal(("mango", "Mango", "None"), (line.Mode!.Key, line.Mode.Name, line.SwitchCost));
        Assert.Equal(["cabeza", "mango"], line.Modes.Select(m => m.Key));
        Assert.StartsWith("1d4", line.Damage, StringComparison.Ordinal);
        Assert.Equal(["light"], line.Properties);
        Assert.Contains("Requires Strength 16; you have 14.", line.Warnings);
    }

    [Fact]
    public async Task An_unknown_mode_is_refused_at_its_field()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, 14);
        var mace = await s.Dm.AddItemAsync(hero, new { templateId = await s.Player.SrdItemIdAsync(Mace), quantity = 1 });
        var pistol = await s.Dm.AddItemAsync(hero, new { templateId = await s.Player.SrdItemIdAsync("Pistola de ejemplo"), quantity = 1 });

        var unknown = await s.Player.PatchItemAsync(hero, mace.Id, new { system = new { activeMode = "garra" } });
        var single = await s.Player.PatchItemAsync(hero, pistol.Id, new { system = new { activeMode = "cabeza" } });
        var invalid = await s.Player.PatchItemAsync(hero, mace.Id, new { system = new { activeMode = 3 } });

        foreach (var response in new[] { unknown, single, invalid })
        {
            Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
            using var problem = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
            Assert.True(problem.RootElement.GetProperty("errors").TryGetProperty("system.activeMode", out _), problem.RootElement.ToString());
        }

        Assert.Equal("cabeza", (await s.Player.GetInventoryAsync(hero)).Items.Single(i => i.Id == mace.Id).System["activeMode"]!.GetValue<string>());
    }

    [Fact]
    public async Task An_item_mode_condition_needs_a_mode_of_some_item()
    {
        var admin = await factory.CreateAdminClientAsync();

        var known = await admin.PostAsync(PacksUrl, Json(ConditionPack("modos-buenos", "cabeza")));
        var errors = await ImportErrorsAsync(admin, ConditionPack("modos-malos", "garra"));

        Assert.True(known.StatusCode == HttpStatusCode.Created, await known.Content.ReadAsStringAsync());
        Assert.Contains(errors, e => e.StartsWith("feats[0].modifiers[0].condition:", StringComparison.Ordinal) && e.Contains("garra", StringComparison.Ordinal));
    }
}
