using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Core.Api.Tests;

public partial class CharacterEndpointsTests
{
    [Fact]
    public async Task Submit_and_approve_activates_the_character_at_full_hit_points()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Listo" });
        await ReadyAsync(s.Player, character.Id, "fighter", 2);

        var request = await SubmitAsync(s.Player, character.Id);
        Assert.Equal("Activate", request.Type);
        var duplicate = await s.Player.Client.PostAsync($"{CharacterUrl(character.Id)}/submit", null);
        Assert.Equal(HttpStatusCode.Conflict, duplicate.StatusCode);

        await ApproveAsync(s.Dm, request.Id);

        var detail = await GetDetailAsync(s.Player, character.Id);
        Assert.Equal("Active", detail.Status);
        Assert.Equal(16, detail.HitPointsCurrent);
    }

    [Fact]
    public async Task A_character_without_race_or_class_cannot_be_submitted()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Incompleto" });
        var url = $"{CharacterUrl(character.Id)}/submit";

        var bare = await s.Player.Client.PostAsync(url, null);
        await PatchSheetAsync(s.Player, character.Id, new { raceIndex = "half-orc" });
        var withRace = await s.Player.Client.PostAsync(url, null);

        Assert.Equal(HttpStatusCode.BadRequest, bare.StatusCode);
        Assert.Contains("Choose a race", await bare.Content.ReadAsStringAsync(), StringComparison.Ordinal);
        Assert.Equal(HttpStatusCode.BadRequest, withRace.StatusCode);
        Assert.Contains("Choose a class", await withRace.Content.ReadAsStringAsync(), StringComparison.Ordinal);
    }

    [Fact]
    public async Task Approving_twice_returns_409()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Dos veces" });
        await ReadyAsync(s.Player, character.Id);
        var request = await SubmitAsync(s.Player, character.Id);
        await ApproveAsync(s.Dm, request.Id);

        var again = await s.Dm.Client.PostAsJsonAsync($"/api/v1/change-requests/{request.Id}/approve", new { });

        Assert.Equal(HttpStatusCode.Conflict, again.StatusCode);
    }

    [Fact]
    public async Task Direct_activation_approves_pending_activation_requests()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Directo" });
        await ReadyAsync(s.Player, character.Id);
        var request = await SubmitAsync(s.Player, character.Id);

        await ActivateAsync(s.Dm, character.Id);

        var after = await GetChangeRequestAsync(s.Player, request.Id);
        Assert.Equal("Approved", after.Status);
        var player = await s.Player.Client.PostAsync($"{CharacterUrl(character.Id)}/activate", null);
        Assert.Equal(HttpStatusCode.Forbidden, player.StatusCode);
    }

    [Fact]
    public async Task Reject_requires_a_comment_and_keeps_the_sheet()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Rechazado" });
        await ActivateAsync(s.Dm, character.Id);
        var request = await PatchSheetForApprovalAsync(s.Player, character.Id, new { name = "Otro" });

        var empty = await s.Dm.Client.PostAsJsonAsync($"/api/v1/change-requests/{request.Id}/reject", new { comment = "" });
        var rejected = await s.Dm.Client.PostAsJsonAsync($"/api/v1/change-requests/{request.Id}/reject", new { comment = "Demasiado oro" });

        Assert.Equal(HttpStatusCode.BadRequest, empty.StatusCode);
        Assert.Equal(HttpStatusCode.OK, rejected.StatusCode);
        var dto = (await rejected.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
        Assert.Equal("Rejected", dto.Status);
        Assert.Equal("Demasiado oro", dto.Comment);
        Assert.Equal("Rechazado", (await GetDetailAsync(s.Player, character.Id)).Name);
    }

    [Fact]
    public async Task Only_the_requester_cancels_a_request()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Cancelable" });
        await ReadyAsync(s.Player, character.Id);
        var request = await SubmitAsync(s.Player, character.Id);

        var byDm = await s.Dm.Client.PostAsync($"/api/v1/change-requests/{request.Id}/cancel", null);
        var byOutsider = await s.Outsider.Client.PostAsync($"/api/v1/change-requests/{request.Id}/cancel", null);
        var byRequester = await s.Player.Client.PostAsync($"/api/v1/change-requests/{request.Id}/cancel", null);

        Assert.Equal(HttpStatusCode.Forbidden, byDm.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, byOutsider.StatusCode);
        Assert.Equal(HttpStatusCode.OK, byRequester.StatusCode);
        Assert.Equal("Cancelled", (await byRequester.Content.ReadFromJsonAsync<ChangeRequestDto>())!.Status);
    }

    [Fact]
    public async Task Change_request_list_shows_all_to_dms_and_own_ones_to_players()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var mine = await CreateAsync(s.Player, s.CampaignId, new { name = "Mío" });
        var theirs = await CreateAsync(other, s.CampaignId, new { name = "Suyo" });
        await ReadyAsync(s.Player, mine.Id);
        await ReadyAsync(other, theirs.Id);
        var myRequest = await SubmitAsync(s.Player, mine.Id);
        var theirRequest = await SubmitAsync(other, theirs.Id);
        await ApproveAsync(s.Dm, theirRequest.Id);

        var all = await ListChangeRequestsAsync(s.Dm, s.CampaignId, null);
        var pending = await ListChangeRequestsAsync(s.Dm, s.CampaignId, "Pending");
        var own = await ListChangeRequestsAsync(s.Player, s.CampaignId, null);
        var invalid = await s.Dm.Client.GetAsync($"/api/v1/campaigns/{s.CampaignId}/change-requests?status=Whatever");

        Assert.Equal(2, all.Count);
        Assert.Equal(myRequest.Id, Assert.Single(pending).Id);
        Assert.Equal(myRequest.Id, Assert.Single(own).Id);
        Assert.Equal(HttpStatusCode.BadRequest, invalid.StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.GetAsync($"/api/v1/change-requests/{theirRequest.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.GetAsync($"/api/v1/change-requests/{theirRequest.Id}")).StatusCode);
    }
}
