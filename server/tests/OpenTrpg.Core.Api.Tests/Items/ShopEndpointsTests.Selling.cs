using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace OpenTrpg.Core.Api.Tests.Items;

public partial class ShopEndpointsTests
{
    [Fact]
    public async Task Selling_pays_the_buyback_percent_and_restocks()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        await s.Dm.GiveMoneyAsync(character.Id, 3000);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId, buybackPercent: 40);
        var sword = await s.Dm.AddShopItemAsync(shop.Id, new { templateId = await s.Dm.SrdItemIdAsync("Longsword"), price = 1500, stock = 2 });
        var bought = await (await s.Player.BuyAsync(shop.Id, character.Id, sword.Id)).ReadTradeAsync();
        var itemId = Assert.Single(bought.Inventory.Items).Id;

        var sold = await (await s.Player.SellAsync(shop.Id, character.Id, itemId)).ReadTradeAsync();

        Assert.Equal(1500 + 600, sold.Inventory.CopperPieces);
        Assert.Empty(sold.Inventory.Items);
        Assert.Equal(("Sale", 600, "Longsword"), (sold.Transaction.Type, sold.Transaction.TotalCp, sold.Transaction.ItemName));
        Assert.Equal(2, Assert.Single((await s.Dm.Client.GetFromJsonAsync<ShopDto>(ItemTestHelpers.ShopUrl(shop.Id)))!.Items).Stock);
    }

    [Fact]
    public async Task Selling_uses_the_template_cost_when_the_shop_does_not_stock_the_item()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var chain = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Chain Mail"), quantity = 1 });
        var keepsake = await s.Player.AddItemAsync(character.Id, new { quantity = 1, overrides = new { name = "Recuerdo" } });
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);

        var sold = await (await s.Player.SellAsync(shop.Id, character.Id, chain.Id)).ReadTradeAsync();

        Assert.Equal(3750, sold.Inventory.CopperPieces);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.SellAsync(shop.Id, character.Id, keepsake.Id)).StatusCode);
    }

    [Fact]
    public async Task Selling_attuned_items_or_more_than_owned_returns_400()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var ring = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Arrow"), quantity = 2, overrides = new { system = new { requiresAttunement = true } } });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, ring.Id, new { system = new { attuned = true } })).StatusCode);
        var arrows = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Arrow"), quantity = 2 });
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);

        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.SellAsync(shop.Id, character.Id, ring.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.SellAsync(shop.Id, character.Id, arrows.Id, 3)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.SellAsync(shop.Id, character.Id, arrows.Id, 2)).StatusCode);
    }

    [Fact]
    public async Task Selling_to_a_closed_shop_returns_409()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var arrows = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Arrow"), quantity = 2 });
        var shop = await s.Dm.CreateShopAsync(s.CampaignId, open: false);

        Assert.Equal(HttpStatusCode.Conflict, (await s.Player.SellAsync(shop.Id, character.Id, arrows.Id)).StatusCode);
    }

    [Fact]
    public async Task Transactions_are_scoped_by_role()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var mine = await s.Player.CreateCharacterAsync(s.CampaignId, "Mío");
        var theirs = await other.CreateCharacterAsync(s.CampaignId, "Suyo");
        await s.Dm.GiveMoneyAsync(mine.Id, 100);
        await s.Dm.GiveMoneyAsync(theirs.Id, 100);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var bread = await s.Dm.AddShopItemAsync(shop.Id, new { overrides = new { name = "Pan" }, price = 2 });
        await (await s.Player.BuyAsync(shop.Id, mine.Id, bread.Id)).ReadTradeAsync();
        await (await s.Player.BuyAsync(shop.Id, mine.Id, bread.Id, 2)).ReadTradeAsync();
        await (await other.BuyAsync(shop.Id, theirs.Id, bread.Id)).ReadTradeAsync();

        var asDm = await GetTransactionsAsync(s.Dm, s.CampaignId, string.Empty);
        var asPlayer = await GetTransactionsAsync(s.Player, s.CampaignId, string.Empty);
        var filtered = await GetTransactionsAsync(s.Dm, s.CampaignId, $"characterId={theirs.Id}");
        var spy = await GetTransactionsAsync(s.Player, s.CampaignId, $"characterId={theirs.Id}");
        var paged = await GetTransactionsAsync(s.Dm, s.CampaignId, "page=2&pageSize=2");

        Assert.Equal(3, asDm.Total);
        Assert.Equal(2, asPlayer.Total);
        Assert.All(asPlayer.Items, t => Assert.Equal("Mío", t.CharacterName));
        Assert.Equal(2, asPlayer.Items[0].Quantity);
        Assert.Equal("Suyo", Assert.Single(filtered.Items).CharacterName);
        Assert.Empty(spy.Items);
        Assert.Single(paged.Items);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Outsider.Client.GetAsync($"/api/v1/campaigns/{s.CampaignId}/transactions")).StatusCode);
    }

    [Fact]
    public async Task Concurrent_updates_of_the_last_stock_fail_on_the_stale_version()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var last = await s.Dm.AddShopItemAsync(shop.Id, new { overrides = new { name = "Última poción", category = "Consumable" }, price = 50, stock = 1 });

        using var scopeA = factory.Services.CreateScope();
        using var scopeB = factory.Services.CreateScope();
        var dbA = scopeA.ServiceProvider.GetRequiredService<AppDbContext>();
        var dbB = scopeB.ServiceProvider.GetRequiredService<AppDbContext>();
        var shopA = await dbA.Shops.Include(x => x.Items).SingleAsync(x => x.Id == shop.Id);
        var shopB = await dbB.Shops.Include(x => x.Items).SingleAsync(x => x.Id == shop.Id);

        shopA.SellToCharacter(last.Id, 1, DateTimeOffset.UtcNow);
        shopB.SellToCharacter(last.Id, 1, DateTimeOffset.UtcNow);
        await dbA.SaveChangesAsync();

        await Assert.ThrowsAsync<DbUpdateConcurrencyException>(() => dbB.SaveChangesAsync());
        Assert.Equal(0, Assert.Single((await s.Dm.Client.GetFromJsonAsync<ShopDto>(ItemTestHelpers.ShopUrl(shop.Id)))!.Items).Stock);
    }

    [Fact]
    public async Task Concurrent_money_changes_of_a_character_fail_on_the_stale_version()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        await s.Dm.GiveMoneyAsync(character.Id, 100);

        using var scopeA = factory.Services.CreateScope();
        using var scopeB = factory.Services.CreateScope();
        var dbA = scopeA.ServiceProvider.GetRequiredService<AppDbContext>();
        var dbB = scopeB.ServiceProvider.GetRequiredService<AppDbContext>();
        var characterA = await dbA.Characters.SingleAsync(x => x.Id == character.Id);
        var characterB = await dbB.Characters.SingleAsync(x => x.Id == character.Id);

        characterA.AdjustMoney(-100, DateTimeOffset.UtcNow);
        characterB.AdjustMoney(-100, DateTimeOffset.UtcNow);
        await dbA.SaveChangesAsync();

        await Assert.ThrowsAsync<DbUpdateConcurrencyException>(() => dbB.SaveChangesAsync());
        Assert.Equal(0, (await s.Player.GetInventoryAsync(character.Id)).CopperPieces);
    }

    private static async Task<PagedResult<TransactionDto>> GetTransactionsAsync(SignedInUser actor, Guid campaignId, string query)
    {
        var response = await actor.Client.GetAsync($"/api/v1/campaigns/{campaignId}/transactions?{query}");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<PagedResult<TransactionDto>>())!;
    }
}
