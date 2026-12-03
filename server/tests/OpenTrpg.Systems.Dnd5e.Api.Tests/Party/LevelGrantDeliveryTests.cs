using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.LevelGrants;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.Party.PartyEndpointsTests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Party;

[Collection(CatalogCollection.Name)]
public class LevelGrantDeliveryTests(CatalogApiFactory factory)
{
    [Fact]
    public async Task A_granted_level_is_listed_as_sent_then_seen_once_then_completed()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await FirstLevelFighterAsync(s, "Tordek");
        await GrantAsync(s.Dm, s.CampaignId, hero.Id);

        var sent = Assert.Single(await ListAsync(s.Dm, s.CampaignId));
        Assert.Equal((hero.Id, "Tordek", 2, s.Dm.Id), (sent.CharacterId, sent.CharacterName, sent.Level, sent.GrantedByUserId));
        Assert.Equal(((DateTimeOffset?)null, (DateTimeOffset?)null), (sent.SeenAt, sent.CompletedAt));

        Assert.Equal(HttpStatusCode.NoContent, (await SeenAsync(s.Player, hero.Id)).StatusCode);
        var seen = Assert.Single(await ListAsync(s.Owner, s.CampaignId));
        Assert.NotNull(seen.SeenAt);
        Assert.Equal(HttpStatusCode.NoContent, (await SeenAsync(s.Player, hero.Id)).StatusCode);
        Assert.Equal(seen.SeenAt, Assert.Single(await ListAsync(s.Dm, s.CampaignId)).SeenAt);

        var applied = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/level-up", new { classIndex = "fighter", hitPointsRolled = 7, choices = Array.Empty<object>() });
        Assert.Equal(HttpStatusCode.OK, applied.StatusCode);

        var completed = Assert.Single(await ListAsync(s.Dm, s.CampaignId));
        Assert.Equal((sent.Id, seen.SeenAt), (completed.Id, completed.SeenAt));
        Assert.NotNull(completed.CompletedAt);
        Assert.Equal(HttpStatusCode.NoContent, (await SeenAsync(s.Player, hero.Id)).StatusCode);
    }

    [Fact]
    public async Task A_revoked_grant_leaves_the_list_and_a_new_grant_is_listed_first()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var first = await FirstLevelFighterAsync(s, "Regdar");
        var second = await FirstLevelFighterAsync(s, "Lidda");
        await GrantAsync(s.Dm, s.CampaignId, first.Id);

        using (var revoke = new HttpRequestMessage(HttpMethod.Delete, $"{PartyUrl(s.CampaignId)}/grant-level") { Content = JsonContent.Create(new { characterIds = new[] { first.Id } }) })
        {
            Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.SendAsync(revoke)).StatusCode);
        }

        Assert.Empty(await ListAsync(s.Dm, s.CampaignId));
        await GrantAsync(s.Dm, s.CampaignId, first.Id);
        await Task.Delay(20);
        await GrantAsync(s.Dm, s.CampaignId, second.Id);

        Assert.Equal(["Lidda", "Regdar"], (await ListAsync(s.Dm, s.CampaignId)).Select(g => g.CharacterName));
        Assert.Equal(["Lidda"], (await ListAsync(s.Dm, s.CampaignId, "?limit=1")).Select(g => g.CharacterName));
    }

    [Fact]
    public async Task Only_DMs_read_the_list_and_only_the_player_marks_a_grant_as_seen()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await FirstLevelFighterAsync(s, "Mialee");
        await GrantAsync(s.Dm, s.CampaignId, hero.Id);
        var url = $"{PartyUrl(s.CampaignId)}/level-grants";

        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.GetAsync(url)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Outsider.Client.GetAsync(url)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.GetAsync($"{url}?limit=0")).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.GetAsync($"{url}?limit=51")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await SeenAsync(s.Dm, hero.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await SeenAsync(s.Outsider, hero.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await SeenAsync(s.Player, Guid.NewGuid())).StatusCode);
        Assert.Null(Assert.Single(await ListAsync(s.Dm, s.CampaignId)).SeenAt);
    }

    internal static async Task<CharacterDetailDto> FirstLevelFighterAsync(CampaignScenario s, string name)
    {
        var hero = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, name);
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new { classes = new[] { new { classIndex = "fighter", level = 1 } } });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        return hero;
    }

    internal static async Task GrantAsync(SignedInUser dm, Guid campaignId, Guid characterId)
    {
        var response = await dm.Client.PostAsJsonAsync($"{PartyUrl(campaignId)}/grant-level", new { characterIds = new[] { characterId } });
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    internal static Task<HttpResponseMessage> SeenAsync(SignedInUser actor, Guid characterId) =>
        actor.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(characterId)}/level-up/seen", null);

    private static async Task<IReadOnlyList<LevelGrantDto>> ListAsync(SignedInUser dm, Guid campaignId, string query = "")
    {
        var response = await dm.Client.GetAsync($"{PartyUrl(campaignId)}/level-grants{query}");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<List<LevelGrantDto>>())!;
    }
}
