using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Abstractions;
using Microsoft.AspNetCore.SignalR;
using Microsoft.AspNetCore.SignalR.Client;
using OpenTrpg.Systems.Dnd5e.Application;

namespace OpenTrpg.Core.Api.Tests.Realtime;

public sealed partial class RealtimeTests
{
    [Fact]
    public async Task Combat_changes_and_stash_changes_reach_the_campaign()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        await using var connection = await ConnectAsync(s.Player);
        var updated = Expect(connection, CampaignEventTypes.CharacterUpdated);
        var stash = Expect(connection, CampaignEventTypes.PartyStashUpdated);
        await connection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null);

        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/combat", new { inspiration = true })).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/stash/money", new { delta = 10 })).StatusCode);

        Assert.Equal((Guid?)hero.Id, (await updated.WaitAsync(EventTimeout)).CharacterId);
        Assert.Equal(s.CampaignId, (await stash.WaitAsync(EventTimeout)).CampaignId);
    }

    [Fact]
    public async Task The_requester_learns_when_the_dm_resolves_their_request_and_invitations_reach_the_invited_user()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        var newcomer = await factory.CreateSignedInUserAsync("Newcomer");
        await using var connection = await ConnectAsync(s.Player);
        await using var newcomerConnection = await ConnectAsync(newcomer);
        var resolved = Expect(connection, CampaignEventTypes.ChangeRequestResolved);
        var invited = Expect(newcomerConnection, CampaignEventTypes.InvitationReceived);
        await connection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null);

        var pending = await s.Player.Client.PatchAsJsonAsync($"/api/v1/systems/dnd5e/characters/{hero.Id}/sheet", new { name = "Otro nombre" });
        Assert.Equal(HttpStatusCode.Accepted, pending.StatusCode);
        var request = (await pending.Content.ReadFromJsonAsync<OpenTrpg.Core.Application.ChangeRequests.ChangeRequestDto>())!;
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsJsonAsync($"/api/v1/change-requests/{request.Id}/reject", new { comment = "No." })).StatusCode);

        var e = await resolved.WaitAsync(EventTimeout);
        Assert.Equal((s.CampaignId, (Guid?)hero.Id, (Guid?)request.Id), (e.CampaignId, e.CharacterId, e.EntityId));

        var invitation = await s.Owner.InviteAsync(s.CampaignId, newcomer, "Player");
        var i = await invited.WaitAsync(EventTimeout);
        Assert.Equal((s.CampaignId, (Guid?)invitation.Id), (i.CampaignId, i.EntityId));
    }

    [Fact]
    public async Task Handing_an_npc_to_a_player_reaches_the_campaign()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var created = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/characters", new { name = "Escudero", ownerUserId = (Guid?)null });
        Assert.Equal(HttpStatusCode.Created, created.StatusCode);
        var npc = (await created.Content.ReadFromJsonAsync<OpenTrpg.Core.Application.Characters.CharacterDetailDto>())!;
        await using var connection = await ConnectAsync(s.Player);
        var updated = Expect(connection, CampaignEventTypes.CharacterUpdated);
        await connection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null);

        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PutAsJsonAsync($"/api/v1/characters/{npc.Id}/owner", new { ownerUserId = s.Player.Id })).StatusCode);

        Assert.Equal((Guid?)npc.Id, (await updated.WaitAsync(EventTimeout)).CharacterId);
    }

    [Fact]
    public async Task The_owner_hears_about_a_granted_level()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        await using var connection = await ConnectAsync(s.Player);
        var granted = Expect(connection, Dnd5eEventTypes.LevelUpGranted);

        var response = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { hero.Id } });
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);

        Assert.Equal((Guid?)hero.Id, (await granted.WaitAsync(EventTimeout)).CharacterId);
    }

    [Fact]
    public async Task A_rest_request_reaches_the_campaign()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        await using var connection = await ConnectAsync(s.Dm);
        var updated = Expect(connection, CampaignEventTypes.RestRequestUpdated);
        await connection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null);

        var response = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(hero.Id)}/rest-requests", new { kind = "long" });
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);

        Assert.Equal((Guid?)hero.Id, (await updated.WaitAsync(EventTimeout)).CharacterId);
    }
}
