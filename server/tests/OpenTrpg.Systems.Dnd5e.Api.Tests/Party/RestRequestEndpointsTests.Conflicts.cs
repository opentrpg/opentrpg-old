using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Party;
using Microsoft.AspNetCore.Mvc;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.Party.PartyEndpointsTests;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Party;

public partial class RestRequestEndpointsTests
{
    [Fact]
    public async Task Invalid_requests_are_refused()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Validado");
        var draft = await s.Player.CreateCharacterAsync(s.CampaignId, "Borrador");

        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(RequestsUrl(hero.Id), new { kind = "nap" })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(RequestsUrl(hero.Id), new { kind = "long", hitDice = new Dictionary<string, int> { ["fighter"] = 1 } })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(RequestsUrl(hero.Id), new { kind = "short", hitDice = new Dictionary<string, int> { ["wizard"] = 1 } })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(RequestsUrl(hero.Id), new { kind = "short", hitDice = new Dictionary<string, int> { ["fighter"] = 4 } })).StatusCode);
        Assert.Equal(HttpStatusCode.Conflict, (await s.Player.Client.PostAsJsonAsync(RequestsUrl(draft.Id), new { kind = "long" })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.GetAsync($"/api/v1/campaigns/{s.CampaignId}/rest-requests?status=pending")).StatusCode);
    }

    [Fact]
    public async Task Approval_spends_only_the_dice_that_remain()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Menguante");
        await HurtAsync(s.Player, hero.Id, 1);
        var request = await AskAsync(s.Player, hero.Id, new { kind = "short", hitDice = new Dictionary<string, int> { ["fighter"] = 3 } });

        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new { classes = new[] { new { classIndex = "fighter", level = 2 } } });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        await ResolveAsync(s.Dm, request.Id, "approve", null);

        Assert.Equal(2, (await s.Player.GetCharacterAsync(hero.Id)).HitDiceUsed["fighter"]);
    }

    [Fact]
    public async Task A_forced_party_rest_cancels_the_pending_requests()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Paciente");
        var request = await AskAsync(s.Player, hero.Id, new { kind = "short" });

        var party = await RestAsync(s.Dm, s.CampaignId, new { kind = "long" });

        Assert.Null(party.Characters.Single().PendingRest);
        var cancelled = await GetAsync(s.Player, request.Id);
        Assert.Equal(("Cancelled", (Guid?)s.Dm.Id), (cancelled.Status, cancelled.ResolvedByUserId));
    }

    [Fact]
    public async Task A_direct_rest_by_the_dm_cancels_the_pending_request()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Atendido");
        var request = await AskAsync(s.Player, hero.Id, new { kind = "long" });

        var response = await s.Dm.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/rest/long", null);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Null((await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!.PendingRest);
        Assert.Equal("Cancelled", (await GetAsync(s.Dm, request.Id)).Status);
    }
}
