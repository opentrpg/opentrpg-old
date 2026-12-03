using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Domain.Campaigns;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests;

public partial class CampaignMemberEndpointsTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    private const string Owner = CampaignScenario.OwnerRole;

    private const string Dm = CampaignScenario.DmRole;

    private const string Player = CampaignScenario.PlayerRole;

    private const string Outsider = CampaignScenario.OutsiderRole;

    [Theory]
    [InlineData(Owner, HttpStatusCode.OK)]
    [InlineData(Dm, HttpStatusCode.OK)]
    [InlineData(Player, HttpStatusCode.OK)]
    [InlineData(Outsider, HttpStatusCode.NotFound)]
    public async Task List_members_by_role(string actor, HttpStatusCode expected)
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var response = await scenario.As(actor).Client.GetAsync($"{scenario.Url}/members");

        Assert.Equal(expected, response.StatusCode);
        if (expected == HttpStatusCode.OK)
        {
            var members = (await response.Content.ReadFromJsonAsync<List<MemberDto>>())!;
            Assert.Equal(["Owner", "DM", "Player"], members.Select(m => m.Role));
            Assert.Equal(
                [(scenario.Owner.Id, "Owner User", scenario.Owner.Email), (scenario.Dm.Id, "Dm User", scenario.Dm.Email), (scenario.Player.Id, "Player User", scenario.Player.Email)],
                members.Select(m => (m.UserId, m.DisplayName, m.Email)));
        }
    }

    [Theory]
    [InlineData(Owner, "Player", HttpStatusCode.Accepted)]
    [InlineData(Owner, "DM", HttpStatusCode.Accepted)]
    [InlineData(Dm, "Player", HttpStatusCode.Accepted)]
    [InlineData(Dm, "DM", HttpStatusCode.Forbidden)]
    [InlineData(Player, "Player", HttpStatusCode.Forbidden)]
    [InlineData(Player, "DM", HttpStatusCode.Forbidden)]
    [InlineData(Outsider, "Player", HttpStatusCode.NotFound)]
    public async Task Invite_member_by_role(string actor, string role, HttpStatusCode expected)
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var newcomer = await factory.CreateSignedInUserAsync("Newcomer");

        var response = await scenario.As(actor).Client.PostAsJsonAsync($"{scenario.Url}/members", new { userId = newcomer.Id, role });

        Assert.Equal(expected, response.StatusCode);
        if (expected == HttpStatusCode.Accepted)
        {
            var invitation = (await response.Content.ReadFromJsonAsync<CampaignInvitationDto>())!;
            Assert.Equal((newcomer.Id, "Newcomer", newcomer.Email, role), (invitation.UserId, invitation.DisplayName, invitation.Email, invitation.Role));

            Assert.Equal(HttpStatusCode.NotFound, (await newcomer.Client.GetAsync(scenario.Url)).StatusCode);
            var mine = (await newcomer.Client.GetFromJsonAsync<List<MyInvitationDto>>("/api/v1/me/invitations"))!;
            Assert.Equal([invitation.Id], mine.Select(i => i.Id));

            var accept = await newcomer.Client.PostAsync($"/api/v1/invitations/{invitation.Id}/accept", null);
            Assert.Equal(HttpStatusCode.OK, accept.StatusCode);
            var member = (await accept.Content.ReadFromJsonAsync<MemberDto>())!;
            Assert.Equal((newcomer.Id, role), (member.UserId, member.Role));

            var campaign = (await newcomer.Client.GetFromJsonAsync<CampaignDto>(scenario.Url))!;
            Assert.Equal(role, campaign.MyRole);
            Assert.Empty((await newcomer.Client.GetFromJsonAsync<List<MyInvitationDto>>("/api/v1/me/invitations"))!);
        }
        else
        {
            Assert.Equal(HttpStatusCode.NotFound, (await newcomer.Client.GetAsync(scenario.Url)).StatusCode);
        }
    }

    [Fact]
    public async Task Add_existing_member_returns_409()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var asPlayer = await scenario.Owner.Client.PostAsJsonAsync($"{scenario.Url}/members", new { userId = scenario.Player.Id, role = "Player" });
        var ownerAgain = await scenario.Dm.Client.PostAsJsonAsync($"{scenario.Url}/members", new { userId = scenario.Owner.Id, role = "Player" });

        Assert.Equal(HttpStatusCode.Conflict, asPlayer.StatusCode);
        Assert.Equal(409, (await asPlayer.ReadProblemAsync()).GetProperty("status").GetInt32());
        Assert.Equal(HttpStatusCode.Conflict, ownerAgain.StatusCode);
    }

    [Fact]
    public async Task Add_unknown_or_inactive_user_returns_404()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var inactive = await factory.CreateSignedInUserAsync();
        await factory.SetUserActiveAsync(inactive.Id, false);

        var unknown = await scenario.Owner.Client.PostAsJsonAsync($"{scenario.Url}/members", new { userId = Guid.NewGuid(), role = "Player" });
        var deactivated = await scenario.Owner.Client.PostAsJsonAsync($"{scenario.Url}/members", new { userId = inactive.Id, role = "Player" });

        Assert.Equal(HttpStatusCode.NotFound, unknown.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, deactivated.StatusCode);
    }

    [Fact]
    public async Task Add_member_validates_user_and_role()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var newcomer = await factory.CreateSignedInUserAsync();

        var asOwner = await scenario.Owner.Client.PostAsJsonAsync($"{scenario.Url}/members", new { userId = newcomer.Id, role = "Owner" });
        var missing = await scenario.Owner.Client.PostAsJsonAsync($"{scenario.Url}/members", new { role = "dm" });

        Assert.Equal(HttpStatusCode.BadRequest, asOwner.StatusCode);
        Assert.True((await asOwner.ReadProblemAsync()).HasFieldError("role"));
        Assert.Equal(HttpStatusCode.BadRequest, missing.StatusCode);
        var problem = await missing.ReadProblemAsync();
        Assert.True(problem.HasFieldError("userId"));
        Assert.True(problem.HasFieldError("role"));
    }

    [Fact]
    public async Task Promoted_dm_can_add_players_but_not_dms()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        (await scenario.Owner.Client.PatchAsJsonAsync($"{scenario.Url}/members/{scenario.Player.Id}", new { role = "DM" })).EnsureSuccessStatusCode();
        var newcomer = await factory.CreateSignedInUserAsync();

        var asDm = await scenario.Player.Client.PostAsJsonAsync($"{scenario.Url}/members", new { userId = newcomer.Id, role = "DM" });
        var asPlayer = await scenario.Player.Client.PostAsJsonAsync($"{scenario.Url}/members", new { userId = newcomer.Id, role = "Player" });

        Assert.Equal(HttpStatusCode.Forbidden, asDm.StatusCode);
        Assert.Equal(HttpStatusCode.Accepted, asPlayer.StatusCode);
    }

    [Fact]
    public async Task Invitations_can_be_declined_cancelled_and_are_not_duplicated()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var newcomer = await factory.CreateSignedInUserAsync("Newcomer");

        var invitation = await scenario.Owner.InviteAsync(scenario.CampaignId, newcomer, "Player");
        var again = await scenario.Owner.Client.PostAsJsonAsync($"{scenario.Url}/members", new { userId = newcomer.Id, role = "Player" });
        Assert.Equal(HttpStatusCode.Conflict, again.StatusCode);

        var pending = (await scenario.Dm.Client.GetFromJsonAsync<List<CampaignInvitationDto>>($"{scenario.Url}/invitations"))!;
        Assert.Equal([invitation.Id], pending.Select(i => i.Id));
        Assert.Equal("Owner User", pending[0].InvitedByDisplayName);
        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.GetAsync($"{scenario.Url}/invitations")).StatusCode);

        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Player.Client.PostAsync($"/api/v1/invitations/{invitation.Id}/accept", null)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Player.Client.PostAsync($"/api/v1/invitations/{invitation.Id}/decline", null)).StatusCode);

        Assert.Equal(HttpStatusCode.NoContent, (await newcomer.Client.PostAsync($"/api/v1/invitations/{invitation.Id}/decline", null)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await newcomer.Client.PostAsync($"/api/v1/invitations/{invitation.Id}/accept", null)).StatusCode);
        Assert.Empty((await scenario.Dm.Client.GetFromJsonAsync<List<CampaignInvitationDto>>($"{scenario.Url}/invitations"))!);

        var second = await scenario.Dm.InviteAsync(scenario.CampaignId, newcomer, "Player");
        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.DeleteAsync($"{scenario.Url}/invitations/{second.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await scenario.Dm.Client.DeleteAsync($"{scenario.Url}/invitations/{second.Id}")).StatusCode);
        Assert.Empty((await newcomer.Client.GetFromJsonAsync<List<MyInvitationDto>>("/api/v1/me/invitations"))!);
        Assert.Equal(HttpStatusCode.NotFound, (await newcomer.Client.GetAsync(scenario.Url)).StatusCode);
    }
}
