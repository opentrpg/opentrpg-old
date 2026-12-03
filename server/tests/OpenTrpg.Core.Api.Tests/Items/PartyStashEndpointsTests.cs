using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;

namespace OpenTrpg.Core.Api.Tests.Items;

[Collection(CatalogCollection.Name)]
public partial class PartyStashEndpointsTests(CatalogApiFactory factory)
{
    [Fact]
    public async Task Every_member_sees_the_stash_but_only_dms_manage_it()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var url = StashUrl(s.CampaignId);

        var empty = await GetStashAsync(s.Player, s.CampaignId);

        Assert.Equal((0L, true), (empty.CopperPieces, empty.PlayersCanTakeFromStash));
        Assert.Empty(empty.Items);
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.PostAsJsonAsync($"{url}/items", new { overrides = new { name = "Gema" }, quantity = 1 })).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.PostAsJsonAsync($"{url}/gold", new { delta = 100 })).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.PostAsJsonAsync($"{url}/gold/split", new { })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Outsider.Client.GetAsync(url)).StatusCode);
    }

    [Fact]
    public async Task Dm_adds_edits_and_removes_loot()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var gem = await AddAsync(s.Dm, s.CampaignId, new { overrides = new { name = "Gema roja", category = "Other" }, quantity = 3, notes = "Del dragón" });

        Assert.Equal(("Gema roja", 3, "Del dragón", "Dm User"), (gem.Item.Name, gem.Quantity, gem.Notes, gem.AddedByDisplayName));

        var patch = await s.Dm.Client.PatchAsJsonAsync($"{StashUrl(s.CampaignId)}/items/{gem.Id}", new { quantity = 2, notes = (string?)null });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        var patched = (await patch.Content.ReadFromJsonAsync<PartyStashItemDto>())!;
        Assert.Equal((2, (string?)null), (patched.Quantity, patched.Notes));

        Assert.Equal(HttpStatusCode.NoContent, (await s.Dm.Client.DeleteAsync($"{StashUrl(s.CampaignId)}/items/{gem.Id}")).StatusCode);
        Assert.Empty((await GetStashAsync(s.Dm, s.CampaignId)).Items);
        var log = await TransactionsAsync(s.Dm, s.CampaignId);
        Assert.Equal(["StashRemove", "StashAdd"], log.Items.Select(t => t.Type));
        Assert.All(log.Items, t => Assert.Equal(((Guid?)null, (Guid?)null, "Dm User"), (t.ShopId, t.CharacterId, t.ActorDisplayName)));
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.PostAsJsonAsync($"{StashUrl(s.CampaignId)}/items", new { quantity = 1 })).StatusCode);
    }

    [Fact]
    public async Task Taking_two_of_five_leaves_three_and_creates_the_item_on_the_character()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Héroe");
        var arrows = await AddAsync(s.Dm, s.CampaignId, new { templateId = await s.Dm.SrdItemIdAsync("Arrow"), quantity = 5 });

        var stash = await TakeAsync(s.Player, s.CampaignId, arrows.Id, hero.Id, 2);

        Assert.Equal(3, Assert.Single(stash.Items).Quantity);
        var item = Assert.Single((await s.Player.GetInventoryAsync(hero.Id)).Items);
        Assert.Equal(("Arrow", 2), (item.Effective.Name, item.Quantity));
        var response = await s.Player.Client.PostAsJsonAsync($"{StashUrl(s.CampaignId)}/items/{arrows.Id}/take", new { characterId = hero.Id, quantity = 4 });
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task Taking_everything_removes_the_entry()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Héroe");
        var gem = await AddAsync(s.Dm, s.CampaignId, new { overrides = new { name = "Gema" }, quantity = 1 });

        var stash = await TakeAsync(s.Player, s.CampaignId, gem.Id, hero.Id, 1);

        Assert.Empty(stash.Items);
        Assert.Equal("Gema", Assert.Single((await s.Player.GetInventoryAsync(hero.Id)).Items).Effective.Name);
    }

    [Fact]
    public async Task When_players_cannot_take_only_the_dm_moves_loot()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Héroe");
        var gem = await AddAsync(s.Dm, s.CampaignId, new { overrides = new { name = "Gema" }, quantity = 2 });
        var settings = await s.Dm.Client.PatchAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/settings", new { playersCanTakeFromStash = false });
        Assert.Equal(HttpStatusCode.OK, settings.StatusCode);
        Assert.False((await settings.Content.ReadFromJsonAsync<CampaignDto>())!.PlayersCanTakeFromStash);

        var asPlayer = await s.Player.Client.PostAsJsonAsync($"{StashUrl(s.CampaignId)}/items/{gem.Id}/take", new { characterId = hero.Id, quantity = 1 });
        var stash = await TakeAsync(s.Dm, s.CampaignId, gem.Id, hero.Id, 1);
        var itemId = Assert.Single((await s.Player.GetInventoryAsync(hero.Id)).Items).Id;
        var giveBack = await s.Player.Client.PostAsJsonAsync($"{StashUrl(s.CampaignId)}/items/return", new { characterId = hero.Id, characterItemId = itemId, quantity = 1 });

        Assert.Equal(HttpStatusCode.Forbidden, asPlayer.StatusCode);
        Assert.Equal(1, Assert.Single(stash.Items).Quantity);
        Assert.False(stash.PlayersCanTakeFromStash);
        Assert.Equal(HttpStatusCode.Forbidden, giveBack.StatusCode);
    }

    [Fact]
    public async Task Players_only_take_with_their_own_characters()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var theirs = await other.CreateCharacterAsync(s.CampaignId, "Suyo");
        var gem = await AddAsync(s.Dm, s.CampaignId, new { overrides = new { name = "Gema" }, quantity = 2 });

        var response = await s.Player.Client.PostAsJsonAsync($"{StashUrl(s.CampaignId)}/items/{gem.Id}/take", new { characterId = theirs.Id, quantity = 1 });

        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);
    }

    private static string StashUrl(Guid campaignId) => $"/api/v1/campaigns/{campaignId}/stash";

    private static async Task<PartyStashDto> GetStashAsync(SignedInUser actor, Guid campaignId)
    {
        var response = await actor.Client.GetAsync(StashUrl(campaignId));
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<PartyStashDto>())!;
    }

    private static async Task<PartyStashItemDto> AddAsync(SignedInUser dm, Guid campaignId, object body)
    {
        var response = await dm.Client.PostAsJsonAsync($"{StashUrl(campaignId)}/items", body);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<PartyStashItemDto>())!;
    }

    private static async Task<PartyStashDto> TakeAsync(SignedInUser actor, Guid campaignId, Guid itemId, Guid characterId, int quantity)
    {
        var response = await actor.Client.PostAsJsonAsync($"{StashUrl(campaignId)}/items/{itemId}/take", new { characterId, quantity });
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<PartyStashDto>())!;
    }

    private static async Task<PartyStashDto> GoldAsync(SignedInUser dm, Guid campaignId, int deltaCp)
    {
        var response = await dm.Client.PostAsJsonAsync($"{StashUrl(campaignId)}/gold", new { delta = deltaCp });
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<PartyStashDto>())!;
    }

    private static async Task<PagedResult<TransactionDto>> TransactionsAsync(SignedInUser actor, Guid campaignId)
    {
        var response = await actor.Client.GetAsync($"/api/v1/campaigns/{campaignId}/transactions");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<PagedResult<TransactionDto>>())!;
    }
}
