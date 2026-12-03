using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Items;

public partial class ItemModifierEndpointsTests
{
    [Fact]
    public async Task Attacks_include_breakdowns_and_bonuses_of_non_weapon_items()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, str: 16, weaponProficiency: "martial-weapons");
        var sword = await s.Player.AddItemAsync(character.Id, new
        {
            templateId = await s.Player.SrdItemIdAsync("Longsword"),
            quantity = 1,
            overrides = new { name = "Espada bendita", system = new { modifiers = new[] { new { kind = "AttackBonus", value = 1 }, new { kind = "DamageBonus", value = 1 } } } },
        });
        var ringTemplate = await s.Dm.CreateHomebrewAsync(s.CampaignId, new
        {
            name = "Anillo de puntería",
            category = "MagicItem",
            system = new { modifiers = new[] { new { kind = "AttackBonus", value = 1 } } },
        });
        var ring = await s.Player.AddItemAsync(character.Id, new { templateId = ringTemplate.Id, quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, sword.Id, new { equipped = true })).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, ring.Id, new { equipped = true })).StatusCode);

        var detail = await s.Player.GetCharacterAsync(character.Id);

        var attack = detail.Combat.Attacks[0];
        Assert.Equal((7, "1d8+4"), (attack.AttackBonus, attack.Damage));
        Assert.Equal("7 = ability:Strength 3, proficiency:Proficiency 2, item:Espada bendita 1, item:Anillo de puntería 1", Text(attack.AttackBreakdown));
        Assert.Equal("4 = ability:Strength 3, item:Espada bendita 1", Text(attack.DamageBreakdown));
        Assert.Equal("6 = ability:Strength 3, proficiency:Proficiency 2, item:Anillo de puntería 1", Text(detail.Combat.Attacks[^1].AttackBreakdown));
        var effect = Assert.Single(detail.Sheet.ItemEffects);
        Assert.Equal(("Anillo de puntería", "AttackBonus"), (effect.ItemName, effect.Kind));
    }

    private static readonly object[] StrengthBonus = [new { kind = "AbilityBonus", target = "str", value = 2 }];

    [Fact]
    public async Task A_custom_item_without_category_added_by_the_dm_can_be_equipped_and_raises_the_ability()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, str: 14);
        var amulet = await s.Dm.AddItemAsync(character.Id, new { quantity = 1, overrides = new { name = "Amuleto del toro", system = new { modifiers = StrengthBonus } } });
        Assert.Equal(("Other", "AbilityBonus"), (amulet.Effective.Category, Assert.Single(amulet.Effective.Modifiers).Kind));

        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, amulet.Id, new { equipped = true })).StatusCode);

        await AssertStrengthRaisedAsync(s.Player, character.Id, "Amuleto del toro");
    }

    [Fact]
    public async Task A_homebrew_gear_template_with_an_ability_bonus_applies_when_equipped()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, str: 14);
        var template = await s.Dm.CreateHomebrewAsync(s.CampaignId, new { name = "Cinto de cuero", category = "AdventuringGear", system = new { modifiers = StrengthBonus } });
        var belt = await s.Dm.AddItemAsync(character.Id, new { templateId = template.Id, quantity = 1 });

        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, belt.Id, new { equipped = true })).StatusCode);

        await AssertStrengthRaisedAsync(s.Player, character.Id, "Cinto de cuero");
    }

    [Fact]
    public async Task A_custom_item_bought_in_a_shop_keeps_its_modifiers()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var draft = await SetupAsync(s.Player, s.CampaignId, str: 14);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(draft.Id)).StatusCode);
        await s.Dm.GiveMoneyAsync(draft.Id, 1000);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var offer = await s.Dm.AddShopItemAsync(shop.Id, new { overrides = new { name = "Brazal del oso", system = new { modifiers = StrengthBonus } }, price = 500 });

        var bought = Assert.Single((await (await s.Player.BuyAsync(shop.Id, draft.Id, offer.Id)).ReadTradeAsync()).Inventory.Items);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(draft.Id, bought.Id, new { equipped = true })).StatusCode);

        await AssertStrengthRaisedAsync(s.Player, draft.Id, "Brazal del oso");
    }

    [Fact]
    public async Task Plain_gear_without_effects_still_cannot_be_equipped()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var stone = await s.Dm.AddItemAsync(character.Id, new { quantity = 1, overrides = new { name = "Piedra" } });

        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.PatchItemAsync(character.Id, stone.Id, new { equipped = true })).StatusCode);
    }
}
