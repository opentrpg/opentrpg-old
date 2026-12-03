using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Items;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace OpenTrpg.Core.Api.Tests.Items;

[Collection(CatalogCollection.Name)]
public partial class ShopEndpointsTests(CatalogApiFactory factory)
{
    [Fact]
    public async Task Players_only_see_open_shops()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var open = await s.Dm.CreateShopAsync(s.CampaignId, "Abierta");
        var closed = await s.Dm.CreateShopAsync(s.CampaignId, "Cerrada", open: false);

        var asPlayer = await s.Player.Client.GetFromJsonAsync<List<ShopSummaryDto>>($"/api/v1/campaigns/{s.CampaignId}/shops");
        var asDm = await s.Dm.Client.GetFromJsonAsync<List<ShopSummaryDto>>($"/api/v1/campaigns/{s.CampaignId}/shops");

        Assert.Equal(open.Id, Assert.Single(asPlayer!).Id);
        Assert.Equal(["Abierta", "Cerrada"], asDm!.Select(x => x.Name));
        Assert.Equal(HttpStatusCode.NotFound, (await s.Player.Client.GetAsync(ItemTestHelpers.ShopUrl(closed.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.GetAsync(ItemTestHelpers.ShopUrl(closed.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.GetAsync(ItemTestHelpers.ShopUrl(open.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Outsider.Client.GetAsync(ItemTestHelpers.ShopUrl(open.Id))).StatusCode);
    }

    [Fact]
    public async Task New_shops_are_closed_and_only_dms_manage_them()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var shop = await s.Dm.CreateShopAsync(s.CampaignId, "Herrería", open: false);

        Assert.False(shop.IsOpen);
        Assert.Equal(Shop.DefaultBuybackPercent, shop.BuybackPercent);
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/shops", new { name = "Mía" })).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.ShopUrl(shop.Id)}/items", new { overrides = new { name = "x" }, priceCp = 1 })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/shops", new { name = "x", buybackPercent = 150 })).StatusCode);
    }

    [Fact]
    public async Task Dm_edits_shop_items_and_deletes_the_shop()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var sword = await s.Dm.AddShopItemAsync(shop.Id, new { templateId = await s.Dm.SrdItemIdAsync("Longsword"), priceCp = 1500, stock = 2 });
        var custom = await s.Dm.AddShopItemAsync(shop.Id, new { overrides = new { name = "Mapa del tesoro", category = "Other" }, priceCp = 300 });

        Assert.Equal(("Longsword", 2), (sword.Effective.Name, sword.Stock));
        Assert.Null(custom.Stock);

        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.ShopUrl(shop.Id)}/items/{sword.Id}", new { priceCp = 1400, stock = (int?)null, overrides = new { name = "Espada larga" } });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        var updated = (await patch.Content.ReadFromJsonAsync<ShopItemDto>())!;
        Assert.Equal((1400, (int?)null, "Espada larga"), (updated.PriceCp, updated.Stock, updated.Effective.Name));

        Assert.Equal(HttpStatusCode.NoContent, (await s.Dm.Client.DeleteAsync($"{ItemTestHelpers.ShopUrl(shop.Id)}/items/{custom.Id}")).StatusCode);
        var detail = await s.Dm.Client.GetFromJsonAsync<ShopDto>(ItemTestHelpers.ShopUrl(shop.Id));
        Assert.Equal(sword.Id, Assert.Single(detail!.Items).Id);

        Assert.Equal(HttpStatusCode.NoContent, (await s.Dm.Client.DeleteAsync(ItemTestHelpers.ShopUrl(shop.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Dm.Client.GetAsync(ItemTestHelpers.ShopUrl(shop.Id))).StatusCode);
    }

    [Fact]
    public async Task Bulk_add_uses_the_list_price_unless_a_price_is_given()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var shop = await s.Dm.CreateShopAsync(s.CampaignId, "Armería");
        var longsword = await s.Dm.SrdItemIdAsync("Longsword");
        var shield = await s.Dm.SrdItemIdAsync("Shield");
        var homebrew = await s.Dm.CreateHomebrewAsync(s.CampaignId, new { name = "Daga rúnica", category = "Weapon" });

        var response = await s.Dm.Client.PostAsJsonAsync($"{ItemTestHelpers.ShopUrl(shop.Id)}/items/bulk", new
        {
            items = new object[]
            {
                new { templateId = longsword },
                new { templateId = shield, priceCp = 900, stock = 3 },
                new { templateId = homebrew.Id },
            },
        });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var detail = (await response.Content.ReadFromJsonAsync<ShopDto>())!;
        Assert.Equal(
            [("Longsword", 1500, (int?)null), ("Shield", 900, 3), ("Daga rúnica", 0, null)],
            detail.Items.Select(i => (i.Effective.Name, i.PriceCp, i.Stock)));
        Assert.All(detail.Items, i => Assert.NotNull(i.TemplateId));
    }

    [Fact]
    public async Task Bulk_add_is_all_or_nothing_and_only_for_dms()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        var other = await factory.CreateCampaignScenarioAsync();
        var foreign = await other.Dm.CreateHomebrewAsync(other.CampaignId, new { name = "Ajeno", category = "Weapon" });
        var longsword = await s.Dm.SrdItemIdAsync("Longsword");
        var url = $"{ItemTestHelpers.ShopUrl(shop.Id)}/items/bulk";

        var unknown = await s.Dm.Client.PostAsJsonAsync(url, new { items = new[] { new { templateId = longsword }, new { templateId = foreign.Id } } });
        var empty = await s.Dm.Client.PostAsJsonAsync(url, new { items = Array.Empty<object>() });
        var badPrice = await s.Dm.Client.PostAsJsonAsync(url, new { items = new[] { new { templateId = longsword, priceCp = -1 } } });
        var asPlayer = await s.Player.Client.PostAsJsonAsync(url, new { items = new[] { new { templateId = longsword } } });

        Assert.Equal(HttpStatusCode.BadRequest, unknown.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, empty.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, badPrice.StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, asPlayer.StatusCode);
        Assert.Empty((await s.Dm.Client.GetFromJsonAsync<ShopDto>(ItemTestHelpers.ShopUrl(shop.Id)))!.Items);
    }
}
