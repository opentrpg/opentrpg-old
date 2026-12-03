using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Items;

namespace OpenTrpg.Core.Api.Tests.Items;

[Collection(CatalogCollection.Name)]
public partial class CampaignItemEndpointsTests(CatalogApiFactory factory)
{
    private static readonly object Homebrew = new
    {
        name = "Espada de la Luna",
        category = "Weapon",
        subcategory = "Martial Melee",
        cost = 50000,
        weight = 3,
        description = new[] { "Brilla bajo la luna." },
        system = new
        {
            rarity = "Rare",
            requiresAttunement = true,
            damage = new { dice = "1d8", type = "Radiant" },
            properties = new[] { "finesse" },
            effects = new[] { "Luz 20 ft" },
        },
    };

    [Fact]
    public async Task Homebrew_is_visible_to_members_when_searching_with_source_homebrew()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var item = await s.Dm.CreateHomebrewAsync(s.CampaignId, Homebrew);

        var homebrew = await SearchAsync(s.Player, s.CampaignId, "source=homebrew");
        var srdOnly = await SearchAsync(s.Player, s.CampaignId, "source=catalog&search=espada");
        var all = await SearchAsync(s.Player, s.CampaignId, "search=espada de la");

        var summary = Assert.Single(homebrew.Items);
        Assert.Equal((item.Id, "homebrew", "Weapon", "Rare"), (summary.Id, summary.Source, summary.Category, summary.Rarity));
        Assert.Empty(srdOnly.Items);
        Assert.Contains(all.Items, i => i.Id == item.Id);
        Assert.Equal("srd", (await SearchAsync(s.Player, s.CampaignId, "search=chain mail&source=all")).Items.First().Source);
        Assert.Equal(["Luz 20 ft"], item.Effects);
        Assert.Equal("homebrew", item.Source);
    }

    [Fact]
    public async Task Homebrew_of_another_campaign_is_not_listed()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateCampaignScenarioAsync();
        await other.Dm.CreateHomebrewAsync(other.CampaignId, Homebrew);

        Assert.Empty((await SearchAsync(s.Player, s.CampaignId, "source=homebrew")).Items);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Outsider.Client.GetAsync(ItemTestHelpers.ItemsUrl(s.CampaignId))).StatusCode);
    }

    [Fact]
    public async Task Catalog_item_detail_returns_homebrew_only_to_members_of_its_campaign()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var item = await s.Dm.CreateHomebrewAsync(s.CampaignId, Homebrew);
        var srdId = await s.Player.SrdItemIdAsync("Chain Mail");

        var asMember = await s.Player.Client.GetAsync($"/api/v1/systems/dnd5e/catalog/items/{item.Id}");
        var asOutsider = await s.Outsider.Client.GetAsync($"/api/v1/systems/dnd5e/catalog/items/{item.Id}");
        var srdAsOutsider = await s.Outsider.Client.GetAsync($"/api/v1/systems/dnd5e/catalog/items/{srdId}");

        Assert.Equal(HttpStatusCode.OK, asMember.StatusCode);
        var detail = (await asMember.Content.ReadFromJsonAsync<ItemDetailDto>())!;
        Assert.Equal((item.Id, s.CampaignId, false), (detail.Id, detail.CampaignId, detail.IsCatalog));
        Assert.Equal(HttpStatusCode.NotFound, asOutsider.StatusCode);
        Assert.Equal(HttpStatusCode.OK, srdAsOutsider.StatusCode);
    }

    [Fact]
    public async Task Campaign_item_detail_serves_srd_and_homebrew()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var item = await s.Dm.CreateHomebrewAsync(s.CampaignId, Homebrew);
        var srdId = await s.Player.SrdItemIdAsync("Chain Mail");

        var homebrew = await s.Player.Client.GetFromJsonAsync<ItemDetailDto>($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{item.Id}");
        var srd = await s.Player.Client.GetFromJsonAsync<ItemDetailDto>($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{srdId}");

        Assert.NotNull(srd);
        Assert.Equal("Espada de la Luna", homebrew!.Name);
        Assert.Equal((16, "srd"), (srd.ArmorClassBase, srd.Source));
    }

    [Fact]
    public async Task Only_dms_manage_homebrew()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var item = await s.Dm.CreateHomebrewAsync(s.CampaignId, Homebrew);

        var create = await s.Player.Client.PostAsJsonAsync(ItemTestHelpers.ItemsUrl(s.CampaignId), Homebrew);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{item.Id}", new { name = "Mía" });
        var delete = await s.Player.Client.DeleteAsync($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{item.Id}");

        Assert.Equal(HttpStatusCode.Forbidden, create.StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, patch.StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, delete.StatusCode);
    }

    private static async Task<PagedResult<ItemSummaryDto>> SearchAsync(SignedInUser actor, Guid campaignId, string query)
    {
        var response = await actor.Client.GetAsync($"{ItemTestHelpers.ItemsUrl(campaignId)}?{query}");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<PagedResult<ItemSummaryDto>>())!;
    }
}
