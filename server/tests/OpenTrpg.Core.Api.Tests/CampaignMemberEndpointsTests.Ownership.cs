using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.Characters;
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
    public async Task Transfer_ownership_by_role(string actor, HttpStatusCode expected)
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var response = await scenario.As(actor).Client.PostAsJsonAsync(
            $"{scenario.Url}/transfer-ownership",
            new { toUserId = scenario.Player.Id, previousOwnerRole = "DM" });

        Assert.Equal(expected, response.StatusCode);
        var campaign = (await scenario.Player.Client.GetFromJsonAsync<CampaignDto>(scenario.Url))!;
        Assert.Equal(expected == HttpStatusCode.OK ? scenario.Player.Id : scenario.Owner.Id, campaign.OwnerId);
    }

    [Theory]
    [InlineData("DM")]
    [InlineData("Player")]
    public async Task Transfer_changes_owner_keeps_previous_owner_with_given_role_and_records_it(string previousOwnerRole)
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var response = await scenario.Owner.Client.PostAsJsonAsync(
            $"{scenario.Url}/transfer-ownership",
            new { toUserId = scenario.Dm.Id, previousOwnerRole });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var campaign = (await response.Content.ReadFromJsonAsync<CampaignDto>())!;
        Assert.Equal(scenario.Dm.Id, campaign.OwnerId);
        Assert.Equal("Dm User", campaign.OwnerDisplayName);
        Assert.Equal(previousOwnerRole, campaign.MyRole);
        Assert.True(campaign.UpdatedAt >= campaign.CreatedAt);
        Assert.Equal("Owner", campaign.Members.Single(m => m.UserId == scenario.Dm.Id).Role);
        Assert.Equal(previousOwnerRole, campaign.Members.Single(m => m.UserId == scenario.Owner.Id).Role);
        Assert.Single(campaign.Members, m => m.Role == "Owner");

        var newOwnerView = (await scenario.Dm.Client.GetFromJsonAsync<CampaignDto>(scenario.Url))!;
        Assert.Equal("Owner", newOwnerView.MyRole);

        await factory.WithDbAsync(async db =>
        {
            var transfer = await db.OwnershipTransfers.SingleAsync(t => t.CampaignId == scenario.CampaignId);
            Assert.Equal(scenario.Owner.Id, transfer.FromUserId);
            Assert.Equal(scenario.Dm.Id, transfer.ToUserId);
            Assert.Equal(Enum.Parse<CampaignRole>(previousOwnerRole), transfer.PreviousOwnerNewRole);
        });

        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PostAsync($"{scenario.Url}/leave", null)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await scenario.Owner.Client.PostAsync($"{scenario.Url}/leave", null)).StatusCode);
    }

    [Fact]
    public async Task Transfer_rejects_self_non_members_and_invalid_roles()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var url = $"{scenario.Url}/transfer-ownership";

        var toSelf = await scenario.Owner.Client.PostAsJsonAsync(url, new { toUserId = scenario.Owner.Id, previousOwnerRole = "DM" });
        var toOutsider = await scenario.Owner.Client.PostAsJsonAsync(url, new { toUserId = scenario.Outsider.Id, previousOwnerRole = "DM" });
        var keepOwner = await scenario.Owner.Client.PostAsJsonAsync(url, new { toUserId = scenario.Dm.Id, previousOwnerRole = "Owner" });

        Assert.Equal(HttpStatusCode.BadRequest, toSelf.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, toOutsider.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, keepOwner.StatusCode);
        Assert.True((await keepOwner.ReadProblemAsync()).HasFieldError("previousOwnerRole"));

        var campaign = (await scenario.Owner.Client.GetFromJsonAsync<CampaignDto>(scenario.Url))!;
        Assert.Equal(scenario.Owner.Id, campaign.OwnerId);
        await factory.WithDbAsync(async db =>
            Assert.False(await db.OwnershipTransfers.AnyAsync(t => t.CampaignId == scenario.CampaignId)));
    }

    [Fact]
    public async Task Player_with_characters_cannot_become_dm_until_they_are_reassigned()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var url = $"{scenario.Url}/members/{scenario.Player.Id}";
        var first = await CreatePlayerCharacterAsync(scenario, "Brisa");
        await CreatePlayerCharacterAsync(scenario, "Albor");

        var blocked = await scenario.Owner.Client.PatchAsJsonAsync(url, new { role = "DM" });

        Assert.Equal(HttpStatusCode.Conflict, blocked.StatusCode);
        Assert.Equal(
            "Player User has characters in the campaign (Albor, Brisa). Reassign them or turn them into NPCs before making them DM.",
            await ReadDetailAsync(blocked));
        Assert.Equal("Player", await RoleOfAsync(scenario, scenario.Player.Id));

        var characters = (await scenario.Owner.Client.GetFromJsonAsync<List<CharacterSummaryDto>>($"{scenario.Url}/characters"))!;
        foreach (var character in characters)
        {
            (await scenario.Owner.Client.PutAsJsonAsync($"/api/v1/characters/{character.Id}/owner", new { ownerUserId = (Guid?)null })).EnsureSuccessStatusCode();
        }

        var promoted = await scenario.Owner.Client.PatchAsJsonAsync(url, new { role = "DM" });

        Assert.Equal(HttpStatusCode.OK, promoted.StatusCode);
        Assert.Equal("DM", await RoleOfAsync(scenario, scenario.Player.Id));
        Assert.Equal(HttpStatusCode.OK, (await scenario.Player.Client.GetAsync($"/api/v1/characters/{first}")).StatusCode);
    }

    [Fact]
    public async Task Player_without_characters_becomes_dm_and_a_dm_goes_back_to_player()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var promoted = await scenario.Owner.Client.PatchAsJsonAsync($"{scenario.Url}/members/{scenario.Player.Id}", new { role = "DM" });
        var demoted = await scenario.Owner.Client.PatchAsJsonAsync($"{scenario.Url}/members/{scenario.Dm.Id}", new { role = "Player" });

        Assert.Equal(HttpStatusCode.OK, promoted.StatusCode);
        Assert.Equal(HttpStatusCode.OK, demoted.StatusCode);
        Assert.Equal("DM", await RoleOfAsync(scenario, scenario.Player.Id));
        Assert.Equal("Player", await RoleOfAsync(scenario, scenario.Dm.Id));
    }

    [Fact]
    public async Task Ownership_cannot_go_to_a_player_with_characters()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        await CreatePlayerCharacterAsync(scenario, "Brisa");

        var response = await scenario.Owner.Client.PostAsJsonAsync(
            $"{scenario.Url}/transfer-ownership",
            new { toUserId = scenario.Player.Id, previousOwnerRole = "Player" });

        Assert.Equal(HttpStatusCode.Conflict, response.StatusCode);
        Assert.Equal(
            "Player User has characters in the campaign (Brisa). Reassign them or turn them into NPCs before making them DM.",
            await ReadDetailAsync(response));
        var campaign = (await scenario.Owner.Client.GetFromJsonAsync<CampaignDto>(scenario.Url))!;
        Assert.Equal(scenario.Owner.Id, campaign.OwnerId);
        await factory.WithDbAsync(async db =>
            Assert.False(await db.OwnershipTransfers.AnyAsync(t => t.CampaignId == scenario.CampaignId)));
    }

    private static async Task<Guid> CreatePlayerCharacterAsync(CampaignScenario scenario, string name)
    {
        var response = await scenario.Player.Client.PostAsJsonAsync($"{scenario.Url}/characters", new { name });
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!.Id;
    }

    private static async Task<string?> ReadDetailAsync(HttpResponseMessage response) =>
        (await response.ReadProblemAsync()).GetProperty("detail").GetString();

    private static async Task<string> RoleOfAsync(CampaignScenario scenario, Guid userId)
    {
        var campaign = (await scenario.Owner.Client.GetFromJsonAsync<CampaignDto>(scenario.Url))!;
        return campaign.Members.Single(m => m.UserId == userId).Role;
    }
}
