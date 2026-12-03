using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Systems.Dnd5e.Application.Items;

namespace OpenTrpg.Core.Api.Tests.Items;

public partial class ShopEndpointsTests
{
    [Fact]
    public async Task Buying_subtracts_money_and_stock_and_records_the_transaction()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        await s.Dm.GiveMoneyAsync(character.Id, 10000);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId, "Armería");
        var chain = await s.Dm.AddShopItemAsync(shop.Id, new { templateId = await s.Dm.SrdItemIdAsync("Chain Mail"), priceCp = 7500, stock = 2 });

        var result = await (await s.Player.BuyAsync(shop.Id, character.Id, chain.Id)).ReadTradeAsync();

        Assert.Equal(2500, result.Inventory.CopperPieces);
        var item = Assert.Single(result.Inventory.Items);
        Assert.Equal(("Chain Mail", 1), (item.Effective.Name, item.Quantity));
        Assert.Equal(("Purchase", "Chain Mail", 1, 7500, "Armería", "Activo"), (result.Transaction.Type, result.Transaction.ItemName, result.Transaction.Quantity, result.Transaction.TotalCp, result.Transaction.ShopName, result.Transaction.CharacterName));
        var shopAfter = await s.Player.Client.GetFromJsonAsync<ShopDto>(ItemTestHelpers.ShopUrl(shop.Id));
        Assert.Equal(1, Assert.Single(shopAfter!.Items).Stock);
    }

    [Fact]
    public async Task Buying_stackable_items_accumulates_them()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        await s.Dm.GiveMoneyAsync(character.Id, 1000);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var arrows = await s.Dm.AddShopItemAsync(shop.Id, new { templateId = await s.Dm.SrdItemIdAsync("Arrow"), priceCp = 5 });

        await (await s.Player.BuyAsync(shop.Id, character.Id, arrows.Id, 20)).ReadTradeAsync();
        var result = await (await s.Player.BuyAsync(shop.Id, character.Id, arrows.Id, 10)).ReadTradeAsync();

        Assert.Equal(30, Assert.Single(result.Inventory.Items).Quantity);
        Assert.Equal(850, result.Inventory.CopperPieces);
    }

    [Fact]
    public async Task Buying_without_enough_money_returns_400_and_changes_nothing()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        await s.Dm.GiveMoneyAsync(character.Id, 100);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var chain = await s.Dm.AddShopItemAsync(shop.Id, new { templateId = await s.Dm.SrdItemIdAsync("Chain Mail"), priceCp = 7500, stock = 1 });

        var response = await s.Player.BuyAsync(shop.Id, character.Id, chain.Id);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var inventory = await s.Player.GetInventoryAsync(character.Id);
        Assert.Equal(100, inventory.CopperPieces);
        Assert.Empty(inventory.Items);
        Assert.Equal(1, Assert.Single((await s.Dm.Client.GetFromJsonAsync<ShopDto>(ItemTestHelpers.ShopUrl(shop.Id)))!.Items).Stock);
    }

    [Fact]
    public async Task Buying_without_stock_returns_400()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        await s.Dm.GiveMoneyAsync(character.Id, 100000);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var chain = await s.Dm.AddShopItemAsync(shop.Id, new { templateId = await s.Dm.SrdItemIdAsync("Chain Mail"), priceCp = 7500, stock = 1 });

        var tooMany = await s.Player.BuyAsync(shop.Id, character.Id, chain.Id, 2);
        await (await s.Player.BuyAsync(shop.Id, character.Id, chain.Id)).ReadTradeAsync();
        var soldOut = await s.Player.BuyAsync(shop.Id, character.Id, chain.Id);

        Assert.Equal(HttpStatusCode.BadRequest, tooMany.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, soldOut.StatusCode);
        Assert.Equal(100000 - 7500, (await s.Player.GetInventoryAsync(character.Id)).CopperPieces);
    }

    [Fact]
    public async Task Buying_from_a_closed_shop_returns_409()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        await s.Dm.GiveMoneyAsync(character.Id, 1000);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId, open: false);
        var item = await s.Dm.AddShopItemAsync(shop.Id, new { overrides = new { name = "Pan" }, priceCp = 2 });

        var response = await s.Player.BuyAsync(shop.Id, character.Id, item.Id);

        Assert.Equal(HttpStatusCode.Conflict, response.StatusCode);
    }

    [Fact]
    public async Task Buying_for_another_players_character_returns_403()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        await s.Dm.GiveMoneyAsync(character.Id, 1000);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var item = await s.Dm.AddShopItemAsync(shop.Id, new { overrides = new { name = "Pan" }, priceCp = 2 });

        var response = await other.BuyAsync(shop.Id, character.Id, item.Id);

        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);
        Assert.Equal(1000, (await s.Player.GetInventoryAsync(character.Id)).CopperPieces);
        await (await s.Dm.BuyAsync(shop.Id, character.Id, item.Id)).ReadTradeAsync();
    }

    [Fact]
    public async Task Buying_with_a_character_of_another_campaign_returns_400()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateCampaignScenarioAsync();
        await other.Owner.AddMemberAsync(other.CampaignId, s.Player, CampaignScenario.PlayerRole);
        var foreign = await s.Player.CreateCharacterAsync(other.CampaignId);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var item = await s.Dm.AddShopItemAsync(shop.Id, new { overrides = new { name = "Pan" }, priceCp = 0 });

        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.BuyAsync(shop.Id, foreign.Id, item.Id)).StatusCode);
    }
}
