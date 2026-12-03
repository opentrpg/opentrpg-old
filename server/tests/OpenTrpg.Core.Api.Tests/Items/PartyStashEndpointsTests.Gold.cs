using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;

namespace OpenTrpg.Core.Api.Tests.Items;

public partial class PartyStashEndpointsTests
{
    [Fact]
    public async Task Giving_back_stacks_on_the_stash_entry()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Héroe");
        var arrows = await AddAsync(s.Dm, s.CampaignId, new { templateId = await s.Dm.SrdItemIdAsync("Arrow"), quantity = 5 });
        await TakeAsync(s.Player, s.CampaignId, arrows.Id, hero.Id, 2);
        var taken = Assert.Single((await s.Player.GetInventoryAsync(hero.Id)).Items);

        var response = await s.Player.Client.PostAsJsonAsync($"{StashUrl(s.CampaignId)}/items/return", new { characterId = hero.Id, characterItemId = taken.Id, quantity = 1 });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var stash = (await response.Content.ReadFromJsonAsync<PartyStashDto>())!;
        Assert.Equal((arrows.Id, 4), (Assert.Single(stash.Items).Id, stash.Items[0].Quantity));
        Assert.Equal(1, Assert.Single((await s.Player.GetInventoryAsync(hero.Id)).Items).Quantity);
    }

    [Fact]
    public async Task Gold_is_added_withdrawn_and_never_below_zero()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        await GoldAsync(s.Dm, s.CampaignId, 500);
        var stash = await GoldAsync(s.Dm, s.CampaignId, -200);
        var tooMuch = await s.Dm.Client.PostAsJsonAsync($"{StashUrl(s.CampaignId)}/money", new { delta = -301 });

        Assert.Equal(300, stash.CopperPieces);
        Assert.Equal(HttpStatusCode.BadRequest, tooMuch.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.PostAsJsonAsync($"{StashUrl(s.CampaignId)}/money", new { delta = 0 })).StatusCode);
        var log = await TransactionsAsync(s.Dm, s.CampaignId);
        Assert.Equal([("StashMoneyAdd", 200), ("StashMoneyAdd", 500)], log.Items.Select(t => (t.Type, t.TotalCp)));
    }

    [Fact]
    public async Task Splitting_1000_cp_among_three_leaves_1_in_the_stash()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var characters = new[]
        {
            await ItemTestHelpers.ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "A"),
            await ItemTestHelpers.ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "B"),
            await ItemTestHelpers.ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "C"),
        };
        await s.Player.CreateCharacterAsync(s.CampaignId, "Borrador sin parte");
        var npc = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/characters", new { name = "Villain", ownerUserId = (Guid?)null });
        var npcId = (await npc.Content.ReadFromJsonAsync<CharacterDetailDto>())!.Id;
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(npcId)).StatusCode);
        await GoldAsync(s.Dm, s.CampaignId, 1000);

        var response = await s.Dm.Client.PostAsJsonAsync($"{StashUrl(s.CampaignId)}/money/split", new { });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(1, (await response.Content.ReadFromJsonAsync<PartyStashDto>())!.CopperPieces);
        foreach (var character in characters)
        {
            Assert.Equal(333, (await s.Player.GetInventoryAsync(character.Id)).CopperPieces);
        }

        var splits = (await TransactionsAsync(s.Dm, s.CampaignId)).Items.Where(t => t.Type == "StashMoneySplit").ToList();
        Assert.Equal(3, splits.Count);
        Assert.All(splits, t => Assert.Equal(333, t.TotalCp));
        Assert.Equal(0, (await s.Dm.GetInventoryAsync(npcId)).CopperPieces);
    }

    [Fact]
    public async Task Splitting_among_some_characters_only_pays_them()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var a = await ItemTestHelpers.ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "A");
        var b = await ItemTestHelpers.ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "B");
        await GoldAsync(s.Dm, s.CampaignId, 101);

        var response = await s.Dm.Client.PostAsJsonAsync($"{StashUrl(s.CampaignId)}/money/split", new { characterIds = new[] { a.Id } });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(0, (await response.Content.ReadFromJsonAsync<PartyStashDto>())!.CopperPieces);
        Assert.Equal((101, 0), ((await s.Player.GetInventoryAsync(a.Id)).CopperPieces, (await s.Player.GetInventoryAsync(b.Id)).CopperPieces));
    }

    [Fact]
    public async Task Transactions_list_the_take_with_its_actor()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Héroe");
        var gem = await AddAsync(s.Dm, s.CampaignId, new { overrides = new { name = "Gema" }, quantity = 2 });
        await TakeAsync(s.Player, s.CampaignId, gem.Id, hero.Id, 1);

        var asPlayer = await TransactionsAsync(s.Player, s.CampaignId);

        var take = Assert.Single(asPlayer.Items);
        Assert.Equal(("StashTake", "Gema", 1, 0), (take.Type, take.ItemName, take.Quantity, take.TotalCp));
        Assert.Equal((hero.Id, "Héroe", s.Player.Id, "Player User"), (take.CharacterId, take.CharacterName, take.ActorUserId, take.ActorDisplayName));
        Assert.Null(take.ShopId);
        Assert.Null(take.ShopName);
        Assert.Equal(2, (await TransactionsAsync(s.Dm, s.CampaignId)).Total);
    }

    [Fact]
    public async Task Purchases_record_their_actor_too()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Héroe");
        await s.Dm.GiveMoneyAsync(hero.Id, 100);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var bread = await s.Dm.AddShopItemAsync(shop.Id, new { overrides = new { name = "Pan" }, price = 2 });

        var trade = await (await s.Player.BuyAsync(shop.Id, hero.Id, bread.Id)).ReadTradeAsync();

        Assert.Equal((shop.Id, "Tienda", "Player User"), (trade.Transaction.ShopId, trade.Transaction.ShopName, trade.Transaction.ActorDisplayName));
    }
}
