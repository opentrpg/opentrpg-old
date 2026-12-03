using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Items;

namespace OpenTrpg.Core.Api.Tests.Items;

public partial class CampaignItemEndpointsTests
{
    [Fact]
    public async Task Create_validates_the_input()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var response = await s.Dm.Client.PostAsJsonAsync(ItemTestHelpers.ItemsUrl(s.CampaignId), new { name = " ", category = "Sword", system = new { armor = new { @base = 99, addDex = false, stealthDisadvantage = false } } });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = await response.ReadProblemAsync();
        Assert.True(problem.HasFieldError("name"));
        Assert.True(problem.HasFieldError("category"));
        Assert.True(problem.HasFieldError("system.armor.base"));
    }

    [Fact]
    public async Task Patch_changes_only_the_given_fields_and_null_clears()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var item = await s.Dm.CreateHomebrewAsync(s.CampaignId, Homebrew);

        var response = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{item.Id}", new { name = "Espada del Sol", system = new { rarity = (string?)null } });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var updated = (await response.Content.ReadFromJsonAsync<ItemDetailDto>())!;
        Assert.Equal(("Espada del Sol", (string?)null, "1d8", 50000), (updated.Name, updated.Rarity, updated.DamageDice, updated.CostCp));
        Assert.Equal(["Luz 20 ft"], updated.Effects);

        var invalid = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{item.Id}", new { category = "Nope" });
        Assert.Equal(HttpStatusCode.BadRequest, invalid.StatusCode);
    }

    [Fact]
    public async Task Srd_items_cannot_be_edited_or_deleted_through_the_campaign()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var srdId = await s.Dm.SrdItemIdAsync("Chain Mail");

        Assert.Equal(HttpStatusCode.NotFound, (await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{srdId}", new { name = "x" })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Dm.Client.DeleteAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{srdId}")).StatusCode);
    }

    [Fact]
    public async Task Deleting_homebrew_in_use_returns_409()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var inInventory = await s.Dm.CreateHomebrewAsync(s.CampaignId, Homebrew);
        var inShop = await s.Dm.CreateHomebrewAsync(s.CampaignId, Homebrew);
        var unused = await s.Dm.CreateHomebrewAsync(s.CampaignId, Homebrew);
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        await s.Player.AddItemAsync(character.Id, new { templateId = inInventory.Id, quantity = 1 });
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        await s.Dm.AddShopItemAsync(shop.Id, new { templateId = inShop.Id, price = 100 });

        var deleteUsed = await s.Dm.Client.DeleteAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{inInventory.Id}");
        var deleteInShop = await s.Dm.Client.DeleteAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{inShop.Id}");
        var deleteUnused = await s.Dm.Client.DeleteAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{unused.Id}");

        Assert.Equal(HttpStatusCode.Conflict, deleteUsed.StatusCode);
        Assert.Equal(HttpStatusCode.Conflict, deleteInShop.StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, deleteUnused.StatusCode);
    }

    [Fact]
    public async Task Deleting_a_campaign_deletes_homebrew_shops_and_inventories()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var item = await s.Dm.CreateHomebrewAsync(s.CampaignId, Homebrew);
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        await s.Player.AddItemAsync(character.Id, new { templateId = item.Id, quantity = 1 });
        await s.Dm.GiveMoneyAsync(character.Id, 1000);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var shopItem = await s.Dm.AddShopItemAsync(shop.Id, new { templateId = item.Id, price = 100, stock = 3 });
        (await s.Player.BuyAsync(shop.Id, character.Id, shopItem.Id)).EnsureSuccessStatusCode();

        var response = await s.Owner.Client.DeleteAsync(s.Url);

        Assert.Equal(HttpStatusCode.NoContent, response.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Owner.Client.GetAsync($"/api/v1/systems/dnd5e/catalog/items/{item.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Owner.Client.GetAsync(ItemTestHelpers.ShopUrl(shop.Id))).StatusCode);
    }

    [Fact]
    public async Task Search_filters_by_several_categories_subcategory_prefix_and_indexes()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var armor = await SearchAsync(s.Player, s.CampaignId, "category=Armor,Shield&pageSize=200");
        var simple = await SearchAsync(s.Player, s.CampaignId, "category=Weapon&subcategory=simple&pageSize=200");
        var potions = await SearchAsync(s.Player, s.CampaignId, "subcategory=Potion&search=healing&pageSize=200");
        var byIndex = await SearchAsync(s.Player, s.CampaignId, "indexes=longsword, shield ,unknown-item");
        var badCategory = await s.Player.Client.GetAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}?category=Armor,Nope");

        Assert.Contains(armor.Items, i => i.Name == "Chain Mail");
        Assert.Contains(armor.Items, i => i.Category == "Shield");
        Assert.All(armor.Items, i => Assert.Contains(i.Category, new[] { "Armor", "Shield" }));
        Assert.Equal(14, simple.Total);
        Assert.All(simple.Items, i => Assert.StartsWith("Simple", i.Subcategory));
        Assert.NotEmpty(potions.Items);
        Assert.All(potions.Items, i => Assert.Equal("Potion", i.Subcategory));
        Assert.Equal(["longsword", "shield"], byIndex.Items.Select(i => i.Index).Order());
        Assert.Equal(HttpStatusCode.BadRequest, badCategory.StatusCode);
    }

    [Fact]
    public async Task Search_keeps_only_magic_items_and_sorts_by_price()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var magic = await SearchAsync(s.Player, s.CampaignId, "filter=magic:true&pageSize=200");
        var magicWeapons = await SearchAsync(s.Player, s.CampaignId, "filter=magic:true&subcategory=weapon&pageSize=200");
        var rare = await SearchAsync(s.Player, s.CampaignId, "filter=magic:true&filter=rarity:Rare&pageSize=200");
        var cheapest = await SearchAsync(s.Player, s.CampaignId, "category=Weapon&sort=price&pageSize=200");
        var dearest = await SearchAsync(s.Player, s.CampaignId, "category=Weapon&sort=price-desc&pageSize=200");
        var badSort = await s.Player.Client.GetAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}?sort=weight");
        var badFilter = await s.Player.Client.GetAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}?filter=rarity:Mythic");
        var badFilterKey = await s.Player.Client.GetAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}?filter=weight:1");

        Assert.NotEmpty(magic.Items);
        Assert.All(magic.Items, i => Assert.NotNull(i.Rarity));
        Assert.Contains(magicWeapons.Items, i => i.Category == "Weapon");
        Assert.All(magicWeapons.Items, i => Assert.NotNull(i.Rarity));
        Assert.All(rare.Items, i => Assert.Equal("Rare", i.Rarity));
        var prices = cheapest.Items.TakeWhile(i => i.CostCp != null).Select(i => i.CostCp!.Value).ToList();
        Assert.True(prices.Count > 10);
        Assert.Equal(prices.Order(), prices);
        Assert.All(cheapest.Items.SkipWhile(i => i.CostCp != null), i => Assert.Null(i.CostCp));
        Assert.Equal(prices.Max(), dearest.Items.First().CostCp);
        Assert.Equal(HttpStatusCode.BadRequest, badSort.StatusCode);
        Assert.True((await badFilter.ReadProblemAsync()).HasFieldError("filter"));
        Assert.True((await badFilterKey.ReadProblemAsync()).HasFieldError("filter"));
    }
}
