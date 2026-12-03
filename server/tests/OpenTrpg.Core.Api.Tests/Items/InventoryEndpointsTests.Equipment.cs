using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Items;

namespace OpenTrpg.Core.Api.Tests.Items;

public partial class InventoryEndpointsTests
{
    [Fact]
    public async Task Chain_mail_and_shield_give_armor_class_18_on_the_sheet()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", level = 1 } },
            baseAbilities = new { str = 15, dex = 14, con = 14, @int = 10, wis = 10, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        var chain = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Chain Mail"), quantity = 1 });
        var shield = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Shield"), quantity = 1 });
        Assert.Equal(12, (await s.Player.GetCharacterAsync(character.Id)).Sheet.ArmorClass);

        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, chain.Id, new { equipped = true })).StatusCode);
        Assert.Equal(16, (await s.Player.GetCharacterAsync(character.Id)).Sheet.ArmorClass);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, shield.Id, new { equipped = true })).StatusCode);

        var detail = await s.Player.GetCharacterAsync(character.Id);
        Assert.Equal(18, detail.Sheet.ArmorClass);
        Assert.All(detail.Inventory.Items, i => Assert.True(i.Equipped));
        Assert.Equal(61m, detail.Inventory.TotalWeightLb);
        Assert.Equal(225, detail.Inventory.CarryCapacityLb);
    }

    [Fact]
    public async Task Equipping_a_second_armor_unequips_the_first()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var chain = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Chain Mail"), quantity = 1 });
        var leather = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Leather Armor"), quantity = 1 });

        await s.Player.PatchItemAsync(character.Id, chain.Id, new { equipped = true });
        await s.Player.PatchItemAsync(character.Id, leather.Id, new { equipped = true });

        var items = (await s.Player.GetInventoryAsync(character.Id)).Items.ToDictionary(i => i.Id);
        Assert.False(items[chain.Id].Equipped);
        Assert.True(items[leather.Id].Equipped);
        Assert.Equal(11, (await s.Player.GetCharacterAsync(character.Id)).Sheet.ArmorClass);
    }

    [Fact]
    public async Task Equipping_a_non_equippable_item_returns_400()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var rope = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Rope, hempen (50 feet)"), quantity = 1 });

        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.PatchItemAsync(character.Id, rope.Id, new { equipped = true })).StatusCode);
    }

    [Fact]
    public async Task Attuning_a_fourth_item_returns_409_with_a_code_and_can_replace_one()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        var rings = new List<CharacterItemDto>();
        for (var i = 0; i < 4; i++)
        {
            rings.Add(await s.Dm.AddItemAsync(character.Id, new { quantity = 1, overrides = MagicRing }));
        }

        for (var i = 0; i < 3; i++)
        {
            Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, rings[i].Id, new { system = new { attuned = true } })).StatusCode);
        }

        var fourth = await s.Player.PatchItemAsync(character.Id, rings[3].Id, new { system = new { attuned = true } });

        Assert.Equal(HttpStatusCode.Conflict, fourth.StatusCode);
        var problem = await fourth.Content.ReadFromJsonAsync<System.Text.Json.JsonElement>();
        Assert.Equal("attunement-limit", problem.GetProperty("code").GetString());
        Assert.Equal(3, (await s.Player.GetInventoryAsync(character.Id)).AttunedCount);

        var swap = await s.Player.PatchItemAsync(character.Id, rings[3].Id, new { system = new { attuned = true, replaceAttunedItemId = rings[0].Id } });

        Assert.Equal(HttpStatusCode.OK, swap.StatusCode);
        var inventory = await s.Player.GetInventoryAsync(character.Id);
        Assert.Equal(3, inventory.AttunedCount);
        Assert.False(inventory.Items.Single(i => i.Id == rings[0].Id).Attuned);
        Assert.True(inventory.Items.Single(i => i.Id == rings[3].Id).Attuned);
    }

    [Fact]
    public async Task A_malformed_system_part_returns_400_with_its_field_paths()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        var ring = await s.Dm.AddItemAsync(character.Id, new { quantity = 1, overrides = MagicRing });

        var response = await s.Player.PatchItemAsync(character.Id, ring.Id, new { system = new { attuned = "yes", replaceAttunedItemId = 5 } });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = await response.ReadProblemAsync();
        Assert.True(problem.HasFieldError("system.attuned"));
        Assert.True(problem.HasFieldError("system.replaceAttunedItemId"));
        Assert.False((await s.Player.GetInventoryAsync(character.Id)).Items.Single(i => i.Id == ring.Id).Attuned);
    }
}
