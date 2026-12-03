using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;

namespace OpenTrpg.Core.Api.Tests.Items;

internal static partial class ItemTestHelpers
{
    public static async Task<ItemDetailDto> CreateHomebrewAsync(this SignedInUser dm, Guid campaignId, object body)
    {
        var response = await dm.Client.PostAsJsonAsync(ItemsUrl(campaignId), body);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<ItemDetailDto>())!;
    }

    public static async Task<ShopDto> CreateShopAsync(this SignedInUser dm, Guid campaignId, string name = "Tienda", int? buybackPercent = null, bool open = true)
    {
        var response = await dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{campaignId}/shops", new { name, buybackPercent });
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var shop = (await response.Content.ReadFromJsonAsync<ShopDto>())!;
        if (!open)
        {
            return shop;
        }

        var patch = await dm.Client.PatchAsJsonAsync(ShopUrl(shop.Id), new { isOpen = true });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        return (await patch.Content.ReadFromJsonAsync<ShopDto>())!;
    }

    public static async Task<ShopItemDto> AddShopItemAsync(this SignedInUser dm, Guid shopId, object body)
    {
        var response = await dm.Client.PostAsJsonAsync($"{ShopUrl(shopId)}/items", body);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<ShopItemDto>())!;
    }

    public static Task<HttpResponseMessage> BuyAsync(this SignedInUser actor, Guid shopId, Guid characterId, Guid shopItemId, int quantity = 1) =>
        actor.Client.PostAsJsonAsync($"{ShopUrl(shopId)}/buy", new { characterId, shopItemId, quantity });

    public static Task<HttpResponseMessage> SellAsync(this SignedInUser actor, Guid shopId, Guid characterId, Guid itemId, int quantity = 1) =>
        actor.Client.PostAsJsonAsync($"{ShopUrl(shopId)}/sell", new { characterId, itemId, quantity });

    public static async Task<TradeResultDto> ReadTradeAsync(this HttpResponseMessage response)
    {
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<TradeResultDto>())!;
    }

    public static async Task<CharacterDetailDto> ActiveFighterAsync(SignedInUser owner, SignedInUser dm, Guid campaignId, string name)
    {
        var character = await owner.CreateCharacterAsync(campaignId, name);
        var patch = await owner.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", level = 3 } },
            baseAbilities = new { str = 16, dex = 12, con = 14, @int = 10, wis = 10, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        var activate = await dm.ActivateAsync(character.Id);
        Assert.Equal(HttpStatusCode.OK, activate.StatusCode);
        return (await activate.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
