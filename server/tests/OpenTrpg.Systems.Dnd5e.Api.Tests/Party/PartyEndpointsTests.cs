using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Party;

[Collection(CatalogCollection.Name)]
public partial class PartyEndpointsTests(CatalogApiFactory factory)
{
    [Fact]
    public async Task Players_cannot_use_the_party_tools_and_outsiders_do_not_see_them()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Héroe");

        foreach (var actor in new[] { s.Player, s.Outsider })
        {
            var expected = actor == s.Player ? HttpStatusCode.Forbidden : HttpStatusCode.NotFound;
            Assert.Equal(expected, (await actor.Client.GetAsync(PartyUrl(s.CampaignId))).StatusCode);
            Assert.Equal(expected, (await actor.Client.PostAsJsonAsync($"{PartyUrl(s.CampaignId)}/rest", new { kind = "long" })).StatusCode);
            Assert.Equal(expected, (await actor.Client.PostAsJsonAsync($"{PartyUrl(s.CampaignId)}/adjust", new[] { new { characterId = hero.Id, hitPointsDelta = -1 } })).StatusCode);
        }
    }

    [Fact]
    public async Task The_party_lists_the_active_characters_by_name_with_their_vitals()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Zora");
        var aldo = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Aldo");
        await s.Player.CreateCharacterAsync(s.CampaignId, "Borrador");

        var party = await GetPartyAsync(s.Dm, s.CampaignId);

        Assert.Equal(["Aldo", "Zora"], party.Characters.Select(c => c.Name));
        var member = party.Characters[0];
        Assert.Equal((aldo.Id, s.Player.Id, "Player User", 3), (member.Id, member.OwnerUserId, member.OwnerDisplayName, member.Level));
        Assert.Equal(("fighter", "Fighter"), (member.Classes[0].ClassIndex, member.Classes[0].ClassName));
        Assert.Equal(aldo.Sheet.HitPointsMax, member.HitPointsMax);
        Assert.Equal(member.HitPointsMax, member.HitPointsCurrent);
        Assert.Equal((aldo.Sheet.ArmorClass, aldo.Sheet.Initiative, aldo.Sheet.PassivePerception, aldo.Sheet.Speed),
            (member.ArmorClass, member.Initiative, member.PassivePerception, member.Speed));
        Assert.Empty(member.SpellSlots);
        Assert.Null(member.PactSlots);
    }

    [Fact]
    public async Task A_long_rest_restores_the_hit_points_of_everyone()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var a = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "A");
        var b = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "B");
        await AdjustAsync(s.Dm, s.CampaignId, new[] { new { characterId = a.Id, hitPointsDelta = -5 }, new { characterId = b.Id, hitPointsDelta = -9 } });

        var party = await RestAsync(s.Dm, s.CampaignId, new { kind = "long" });

        Assert.All(party.Characters, c => Assert.Equal(c.HitPointsMax, c.HitPointsCurrent));
    }

    [Fact]
    public async Task A_short_rest_for_some_characters_recovers_their_short_rest_resources_without_spending_hit_dice()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var rested = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Descansa");
        var tired = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "No descansa");
        foreach (var character in new[] { rested, tired })
        {
            var secondWind = character.Resources.Single(r => r.Key == "second-wind");
            Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/resources/{secondWind.Id}/spend", null)).StatusCode);
        }

        await AdjustAsync(s.Dm, s.CampaignId, new[] { new { characterId = rested.Id, hitPointsDelta = -4 } });
        var party = await RestAsync(s.Dm, s.CampaignId, new { kind = "short", characterIds = new[] { rested.Id } });

        var restedDetail = await s.Player.GetCharacterAsync(rested.Id);
        var tiredDetail = await s.Player.GetCharacterAsync(tired.Id);
        Assert.Equal(0, restedDetail.Resources.Single(r => r.Key == "second-wind").Used);
        Assert.Equal(1, tiredDetail.Resources.Single(r => r.Key == "second-wind").Used);
        Assert.Empty(restedDetail.HitDiceUsed);
        Assert.Equal(restedDetail.Sheet.HitPointsMax - 4, party.Characters.Single(c => c.Id == rested.Id).HitPointsCurrent);
    }

    [Fact]
    public async Task Resting_a_character_of_another_campaign_is_not_found()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateCampaignScenarioAsync();
        var stranger = await ActiveFighterAsync(other.Player, other.Dm, other.CampaignId, "Ajeno");

        var response = await s.Dm.Client.PostAsJsonAsync($"{PartyUrl(s.CampaignId)}/rest", new { kind = "long", characterIds = new[] { stranger.Id } });
        var invalid = await s.Dm.Client.PostAsJsonAsync($"{PartyUrl(s.CampaignId)}/rest", new { kind = "nap" });

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, invalid.StatusCode);
    }

    internal static string PartyUrl(Guid campaignId) => $"/api/v1/systems/dnd5e/campaigns/{campaignId}/party";

    internal static Task<CharacterDetailDto> ActiveFighterAsync(SignedInUser owner, SignedInUser dm, Guid campaignId, string name) =>
        ItemTestHelpers.ActiveFighterAsync(owner, dm, campaignId, name);

    internal static async Task<PartyDto> RestAsync(SignedInUser dm, Guid campaignId, object body)
    {
        var response = await dm.Client.PostAsJsonAsync($"{PartyUrl(campaignId)}/rest", body);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<PartyDto>())!;
    }

    private static async Task<PartyDto> GetPartyAsync(SignedInUser dm, Guid campaignId)
    {
        var response = await dm.Client.GetAsync(PartyUrl(campaignId));
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<PartyDto>())!;
    }

    private static async Task<PartyDto> AdjustAsync(SignedInUser dm, Guid campaignId, object body)
    {
        var response = await dm.Client.PostAsJsonAsync($"{PartyUrl(campaignId)}/adjust", body);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<PartyDto>())!;
    }
}
