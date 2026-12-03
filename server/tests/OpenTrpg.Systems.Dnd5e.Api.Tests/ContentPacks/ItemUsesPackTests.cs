using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class ItemUsesPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class ItemUsesPackTests(ItemUsesPackApiFactory factory) : IClassFixture<ItemUsesPackApiFactory>
{
    [Fact]
    public async Task An_item_with_uses_starts_full_spends_charges_and_recovers_with_its_recharge()
    {
        var s = await ScenarioAsync();
        var hero = await FighterAsync(s, null);
        var wand = await s.Dm.AddItemAsync(hero.Id, new { templateId = await ItemIdAsync(s, Wand), quantity = 1 });
        Assert.Equal((3, 3), (wand.Charges, wand.ChargesMax));
        Assert.Equal((3, 3, "ShortRest", (string?)null), (wand.Uses!.Current, wand.Uses.Max, wand.Uses.Recharge, wand.Uses.RechargeText));
        var charm = await s.Dm.AddItemAsync(hero.Id, new { templateId = await ItemIdAsync(s, Charm), quantity = 1 });
        Assert.Equal("Day", charm.Uses!.Recharge);
        var quick = (await s.Player.GetCharacterAsync(hero.Id)).Combat.QuickConsumables.Single(q => q.ItemId == wand.Id);
        Assert.Equal((3, "ShortRest"), (quick.Uses!.Max, quick.Uses.Recharge));

        await UseAsync(s, hero.Id, wand.Id);
        await UseAsync(s, hero.Id, wand.Id);
        var used = await UseAsync(s, hero.Id, charm.Id);
        Assert.Equal(1, used.Items.Single(i => i.Id == wand.Id).Uses!.Current);
        Assert.Equal(0, used.Items.Single(i => i.Id == charm.Id).Charges);

        await PartyAsync(s, "rest", new { kind = "short", characterIds = new[] { hero.Id } });
        var rested = await s.Player.GetInventoryAsync(hero.Id);
        Assert.Equal((3, 0), (rested.Items.Single(i => i.Id == wand.Id).Charges, rested.Items.Single(i => i.Id == charm.Id).Charges));

        await PartyAsync(s, "new-day", new { characterIds = new[] { hero.Id } });
        Assert.Equal(1, (await s.Player.GetInventoryAsync(hero.Id)).Items.Single(i => i.Id == charm.Id).Uses!.Current);
    }

    [Fact]
    public async Task An_item_with_a_partial_regain_recovers_only_that_amount()
    {
        var s = await ScenarioAsync();
        var hero = await FighterAsync(s, null);
        var lantern = await s.Dm.AddItemAsync(hero.Id, new { templateId = await ItemIdAsync(s, Lantern), quantity = 1 });
        for (var i = 0; i < 3; i++)
        {
            await UseAsync(s, hero.Id, lantern.Id);
        }

        await PartyAsync(s, "rest", new { kind = "short", characterIds = new[] { hero.Id } });
        Assert.Equal(3, (await s.Player.GetInventoryAsync(hero.Id)).Items.Single(i => i.Id == lantern.Id).Charges);
    }

    [Fact]
    public async Task Gear_with_uses_does_not_stack_and_items_without_uses_have_none()
    {
        var s = await ScenarioAsync();
        var hero = await FighterAsync(s, null);
        var rope = await ItemIdAsync(s, Rope);
        var first = await s.Dm.AddItemAsync(hero.Id, new { templateId = rope, quantity = 1 });
        var second = await s.Dm.AddItemAsync(hero.Id, new { templateId = rope, quantity = 1 });
        Assert.NotEqual(first.Id, second.Id);
        Assert.Equal(("LongRest", 2), (second.Uses!.Recharge, second.Uses.Current));
        var sword = await s.Dm.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync("Longsword"), quantity = 1 });
        Assert.Null(sword.Uses);
        Assert.Null(sword.ChargesMax);
    }

    [Fact]
    public async Task An_applied_enhancement_option_with_uses_becomes_a_resource_that_recovers_on_a_rest()
    {
        var s = await ScenarioAsync();
        var hero = await FighterAsync(s, Subclass);
        var sword = await s.Dm.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync("Longsword"), quantity = 1 });
        var url = ItemTestHelpers.Dnd5eCharacterUrl(hero.Id);
        var enhanced = await s.Player.Client.PutAsJsonAsync($"{url}/items/{sword.Id}/enhancements", new { options = new[] { Coupling, "usos-ejemplo-engranaje" } });
        Assert.True(enhanced.StatusCode == HttpStatusCode.OK, await enhanced.Content.ReadAsStringAsync());
        var detail = await s.Player.GetCharacterAsync(hero.Id);
        var coupling = detail.Resources.Single(r => r.SourceIndex == Coupling);
        Assert.Equal(("itemEnhancement", "Acople", 1, "ShortRest"), (coupling.SourceKind, coupling.Name, coupling.Max, coupling.Recharge));
        Assert.True(coupling.IsAuto);
        var gear = detail.Resources.Single(r => r.SourceIndex == "usos-ejemplo-engranaje");
        Assert.Equal(("Custom", CouplingText, 2), (gear.Recharge, gear.RechargeText, gear.Max));
        Assert.DoesNotContain(detail.Resources, r => r.SourceIndex == "usos-ejemplo-filo");

        var spend = await s.Player.Client.PostAsJsonAsync($"{url}/resources/{coupling.Id}/spend", new { amount = 1 });
        Assert.True(spend.StatusCode == HttpStatusCode.OK, await spend.Content.ReadAsStringAsync());
        await PartyAsync(s, "rest", new { kind = "short", characterIds = new[] { hero.Id } });
        Assert.Equal(0, (await s.Player.GetCharacterAsync(hero.Id)).Resources.Single(r => r.SourceIndex == Coupling).Used);

        var cleared = await s.Player.Client.PutAsJsonAsync($"{url}/items/{sword.Id}/enhancements", new { options = Array.Empty<string>() });
        Assert.True(cleared.StatusCode == HttpStatusCode.OK, await cleared.Content.ReadAsStringAsync());
        Assert.DoesNotContain((await s.Player.GetCharacterAsync(hero.Id)).Resources, r => r.SourceKind == "itemEnhancement");
    }

    [Fact]
    public async Task Bad_uses_on_items_and_enhancement_options_are_rejected()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = JsonNode.Parse(Pack().ToJsonString().Replace(Id, "usos-malos", StringComparison.Ordinal))!.AsObject();
        var items = pack["items"]!.AsArray();
        items[0]!["uses"] = new JsonObject { ["max"] = 21, ["recharge"] = "ShortRest" };
        items[1]!["uses"] = new JsonObject { ["max"] = 1, ["recharge"] = "dawn" };
        items[2]!["uses"] = new JsonObject { ["max"] = 1, ["recharge"] = "LongRest", ["rechargeText"] = "Texto" };
        items[3]!["uses"] = new JsonObject { ["max"] = 2, ["regain"] = "1d4+mod:wis" };
        var options = pack["optionSets"]![0]!["options"]!.AsArray();
        options[0]!["itemEffects"]!["uses"] = new JsonObject { ["max"] = 0 };
        options[1]!["itemEffects"]!["uses"] = new JsonObject { ["max"] = 1, ["recharge"] = "Custom" };
        options[2]!["itemEffects"]!["uses"] = new JsonObject { ["max"] = 1, ["regain"] = "Mitad" };

        var errors = await ImportErrorsAsync(admin, pack);
        var all = string.Join("\n", errors);
        foreach (var path in new[]
                 {
                     "items[0].uses.max",
                     "items[1].uses.recharge",
                     "items[2].uses.rechargeText",
                     "optionSets[0].options[0].itemEffects.uses.max",
                     "optionSets[0].options[1].itemEffects.uses.rechargeText",
                     "items[3].uses.regain",
                     "optionSets[0].options[2].itemEffects.uses.regain",
                 })
        {
            Assert.True(errors.Any(e => e.StartsWith($"{path}:", StringComparison.Ordinal)), $"{path}\n{all}");
        }
    }
}
