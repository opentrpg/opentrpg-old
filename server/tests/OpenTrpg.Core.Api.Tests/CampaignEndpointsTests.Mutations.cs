using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Campaigns;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests;

public partial class CampaignEndpointsTests
{
    [Theory]
    [InlineData(Owner, HttpStatusCode.OK)]
    [InlineData(Dm, HttpStatusCode.OK)]
    [InlineData(Player, HttpStatusCode.OK)]
    [InlineData(Outsider, HttpStatusCode.NotFound)]
    public async Task Get_campaign_by_role(string actor, HttpStatusCode expected)
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var user = scenario.As(actor);

        var response = await user.Client.GetAsync(scenario.Url);

        Assert.Equal(expected, response.StatusCode);
        if (expected == HttpStatusCode.OK)
        {
            var campaign = (await response.Content.ReadFromJsonAsync<CampaignDto>())!;
            Assert.Equal(actor, campaign.MyRole);
            Assert.Equal(scenario.Owner.Id, campaign.OwnerId);
            Assert.Equal("Owner User", campaign.OwnerDisplayName);
            Assert.Equal(
                [(scenario.Owner.Id, "Owner"), (scenario.Dm.Id, "DM"), (scenario.Player.Id, "Player")],
                campaign.Members.Select(m => (m.UserId, m.Role)));
        }
        else
        {
            Assert.Equal(404, (await response.ReadProblemAsync()).GetProperty("status").GetInt32());
        }
    }

    [Fact]
    public async Task Get_unknown_campaign_returns_404()
    {
        var user = await factory.CreateSignedInUserAsync();

        Assert.Equal(HttpStatusCode.NotFound, (await user.Client.GetAsync($"/api/v1/campaigns/{Guid.NewGuid()}")).StatusCode);
    }

    [Theory]
    [InlineData(Owner, HttpStatusCode.OK)]
    [InlineData(Dm, HttpStatusCode.OK)]
    [InlineData(Player, HttpStatusCode.Forbidden)]
    [InlineData(Outsider, HttpStatusCode.NotFound)]
    public async Task Update_campaign_by_role(string actor, HttpStatusCode expected)
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var response = await scenario.As(actor).Client.PatchAsJsonAsync(scenario.Url, new { name = "Renombrada" });

        Assert.Equal(expected, response.StatusCode);
        var current = (await scenario.Owner.Client.GetFromJsonAsync<CampaignDto>(scenario.Url))!;
        Assert.Equal(expected == HttpStatusCode.OK, current.Name == "Renombrada");
    }

    [Fact]
    public async Task Update_is_partial_and_touches_updated_at()
    {
        var owner = await factory.CreateSignedInUserAsync();
        var created = await owner.CreateCampaignAsync("Original", "Descripción original");
        var url = $"/api/v1/campaigns/{created.Id}";

        var renamed = await owner.Client.PatchAsJsonAsync(url, new { name = "Nueva" });
        Assert.Equal(HttpStatusCode.OK, renamed.StatusCode);
        var afterRename = (await renamed.Content.ReadFromJsonAsync<CampaignDto>())!;
        Assert.Equal("Nueva", afterRename.Name);
        Assert.Equal("Descripción original", afterRename.Description);
        Assert.True(afterRename.UpdatedAt >= created.UpdatedAt);
        Assert.Equal("Owner", afterRename.MyRole);
        Assert.Single(afterRename.Members);

        var described = (await (await owner.Client.PatchAsJsonAsync(url, new { description = "" })).Content.ReadFromJsonAsync<CampaignDto>())!;
        Assert.Equal("Nueva", described.Name);
        Assert.Equal(string.Empty, described.Description);

        var invalid = await owner.Client.PatchAsJsonAsync(url, new { name = "", description = new string('x', 2001) });
        Assert.Equal(HttpStatusCode.BadRequest, invalid.StatusCode);
        var problem = await invalid.ReadProblemAsync();
        Assert.True(problem.HasFieldError("name"));
        Assert.True(problem.HasFieldError("description"));
    }

    [Theory]
    [InlineData(Owner, HttpStatusCode.NoContent)]
    [InlineData(Dm, HttpStatusCode.Forbidden)]
    [InlineData(Player, HttpStatusCode.Forbidden)]
    [InlineData(Outsider, HttpStatusCode.NotFound)]
    public async Task Delete_campaign_by_role(string actor, HttpStatusCode expected)
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var response = await scenario.As(actor).Client.DeleteAsync(scenario.Url);

        Assert.Equal(expected, response.StatusCode);
        var stillThere = await scenario.Owner.Client.GetAsync(scenario.Url);
        Assert.Equal(expected == HttpStatusCode.NoContent ? HttpStatusCode.NotFound : HttpStatusCode.OK, stillThere.StatusCode);
    }

    [Fact]
    public async Task Delete_removes_members_and_transfers_in_cascade()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        (await scenario.Owner.Client.PostAsJsonAsync(
            $"{scenario.Url}/transfer-ownership",
            new { toUserId = scenario.Dm.Id, previousOwnerRole = "DM" })).EnsureSuccessStatusCode();

        var response = await scenario.Dm.Client.DeleteAsync(scenario.Url);

        Assert.Equal(HttpStatusCode.NoContent, response.StatusCode);
        var playerCampaigns = (await scenario.Player.Client.GetFromJsonAsync<List<CampaignSummaryDto>>("/api/v1/campaigns"))!;
        Assert.DoesNotContain(playerCampaigns, c => c.Id == scenario.CampaignId);
        await factory.WithDbAsync(async db =>
        {
            Assert.False(await db.Campaigns.AnyAsync(c => c.Id == scenario.CampaignId));
            Assert.False(await db.CampaignMembers.AnyAsync(m => m.CampaignId == scenario.CampaignId));
            Assert.False(await db.OwnershipTransfers.AnyAsync(t => t.CampaignId == scenario.CampaignId));
        });
    }
}
