using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Domain.Campaigns;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests;

public partial class CampaignMemberEndpointsTests
{
    [Theory]
    [InlineData(Owner, HttpStatusCode.OK)]
    [InlineData(Dm, HttpStatusCode.Forbidden)]
    [InlineData(Player, HttpStatusCode.Forbidden)]
    [InlineData(Outsider, HttpStatusCode.NotFound)]
    public async Task Change_member_role_by_role(string actor, HttpStatusCode expected)
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var response = await scenario.As(actor).Client.PatchAsJsonAsync($"{scenario.Url}/members/{scenario.Player.Id}", new { role = "DM" });

        Assert.Equal(expected, response.StatusCode);
        var playerView = (await scenario.Player.Client.GetFromJsonAsync<CampaignDto>(scenario.Url))!;
        Assert.Equal(expected == HttpStatusCode.OK ? "DM" : "Player", playerView.MyRole);
        if (expected == HttpStatusCode.OK)
        {
            var member = (await response.Content.ReadFromJsonAsync<MemberDto>())!;
            Assert.Equal((scenario.Player.Id, "Player User", "DM"), (member.UserId, member.DisplayName, member.Role));
        }
    }

    [Fact]
    public async Task Change_role_rejects_the_owner_unknown_members_and_invalid_roles()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var outsiderUrl = $"{scenario.Url}/members/{scenario.Outsider.Id}";

        var ownerRole = await scenario.Owner.Client.PatchAsJsonAsync($"{scenario.Url}/members/{scenario.Owner.Id}", new { role = "Player" });
        var notMember = await scenario.Owner.Client.PatchAsJsonAsync(outsiderUrl, new { role = "Player" });
        var toOwner = await scenario.Owner.Client.PatchAsJsonAsync($"{scenario.Url}/members/{scenario.Dm.Id}", new { role = "Owner" });

        Assert.Equal(HttpStatusCode.BadRequest, ownerRole.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, notMember.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, toOwner.StatusCode);
        Assert.True((await toOwner.ReadProblemAsync()).HasFieldError("role"));

        var demoted = await scenario.Owner.Client.PatchAsJsonAsync($"{scenario.Url}/members/{scenario.Dm.Id}", new { role = "Player" });
        Assert.Equal(HttpStatusCode.OK, demoted.StatusCode);
        Assert.Equal("Player", (await demoted.Content.ReadFromJsonAsync<MemberDto>())!.Role);
    }

    [Theory]
    [InlineData(Owner, HttpStatusCode.NoContent)]
    [InlineData(Dm, HttpStatusCode.NoContent)]
    [InlineData(Player, HttpStatusCode.Forbidden)]
    [InlineData(Outsider, HttpStatusCode.NotFound)]
    public async Task Remove_player_by_role(string actor, HttpStatusCode expected)
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var response = await scenario.As(actor).Client.DeleteAsync($"{scenario.Url}/members/{scenario.Player.Id}");

        Assert.Equal(expected, response.StatusCode);
        var playerAccess = await scenario.Player.Client.GetAsync(scenario.Url);
        Assert.Equal(expected == HttpStatusCode.NoContent ? HttpStatusCode.NotFound : HttpStatusCode.OK, playerAccess.StatusCode);
    }

    [Fact]
    public async Task Owner_can_remove_a_dm_but_a_dm_cannot()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var otherDm = await factory.CreateSignedInUserAsync();
        await scenario.Owner.AddMemberAsync(scenario.CampaignId, otherDm, "DM");

        var byDm = await scenario.Dm.Client.DeleteAsync($"{scenario.Url}/members/{otherDm.Id}");
        Assert.Equal(HttpStatusCode.Forbidden, byDm.StatusCode);

        var byOwner = await scenario.Owner.Client.DeleteAsync($"{scenario.Url}/members/{otherDm.Id}");
        Assert.Equal(HttpStatusCode.NoContent, byOwner.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await otherDm.Client.GetAsync(scenario.Url)).StatusCode);
    }

    [Fact]
    public async Task Owner_cannot_be_removed_nor_leave()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var ownerUrl = $"{scenario.Url}/members/{scenario.Owner.Id}";

        var bySelf = await scenario.Owner.Client.DeleteAsync(ownerUrl);
        var byDm = await scenario.Dm.Client.DeleteAsync(ownerUrl);
        var leave = await scenario.Owner.Client.PostAsync($"{scenario.Url}/leave", null);

        Assert.Equal(HttpStatusCode.BadRequest, bySelf.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, byDm.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, leave.StatusCode);
        Assert.Equal(400, (await leave.ReadProblemAsync()).GetProperty("status").GetInt32());
        var campaign = (await scenario.Owner.Client.GetFromJsonAsync<CampaignDto>(scenario.Url))!;
        Assert.Equal("Owner", campaign.MyRole);
        Assert.Equal(3, campaign.Members.Count);
    }

    [Fact]
    public async Task Remove_unknown_member_returns_404()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var response = await scenario.Owner.Client.DeleteAsync($"{scenario.Url}/members/{scenario.Outsider.Id}");

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Theory]
    [InlineData(Owner, HttpStatusCode.BadRequest)]
    [InlineData(Dm, HttpStatusCode.NoContent)]
    [InlineData(Player, HttpStatusCode.NoContent)]
    [InlineData(Outsider, HttpStatusCode.NotFound)]
    public async Task Leave_by_role(string actor, HttpStatusCode expected)
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var user = scenario.As(actor);

        var response = await user.Client.PostAsync($"{scenario.Url}/leave", null);

        Assert.Equal(expected, response.StatusCode);
        var campaigns = (await user.Client.GetFromJsonAsync<List<CampaignSummaryDto>>("/api/v1/campaigns"))!;
        Assert.Equal(actor == Owner, campaigns.Any(c => c.Id == scenario.CampaignId));
        if (expected == HttpStatusCode.NoContent)
        {
            Assert.Equal(HttpStatusCode.NotFound, (await user.Client.GetAsync(scenario.Url)).StatusCode);
        }
    }
}
