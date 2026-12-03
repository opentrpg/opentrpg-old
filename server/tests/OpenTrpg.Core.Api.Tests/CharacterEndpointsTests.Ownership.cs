using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Core.Api.Tests;

public partial class CharacterEndpointsTests
{
    [Theory]
    [InlineData(CampaignScenario.DmRole)]
    [InlineData(CampaignScenario.OwnerRole)]
    public async Task Dm_hands_an_npc_to_a_player_and_turns_it_back_into_an_npc(string role)
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var dm = s.As(role);
        var npc = await CreateAsync(dm, s.CampaignId, new { name = "Escudero", ownerUserId = (Guid?)null });

        var handed = await PutOwnerAsync(dm, npc.Id, new { ownerUserId = s.Player.Id });

        Assert.Equal(s.Player.Id, handed.OwnerUserId);
        Assert.Equal("Player User", handed.OwnerDisplayName);
        Assert.Equal(s.Player.Id, (await GetDetailAsync(s.Player, npc.Id)).OwnerUserId);
        Assert.Equal(s.Player.Id, Assert.Single(await ListAsync(s.Player, s.CampaignId)).OwnerUserId);

        var back = await PutOwnerAsync(dm, npc.Id, new { ownerUserId = (Guid?)null });

        Assert.Null(back.OwnerUserId);
        Assert.Null(back.OwnerDisplayName);
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.GetAsync(CharacterUrl(npc.Id))).StatusCode);
        Assert.Empty(await ListChangeRequestsAsync(s.Dm, s.CampaignId, null));
    }

    [Fact]
    public async Task Dm_reassigns_a_character_between_players()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var second = await factory.CreateSignedInUserAsync("Second Player");
        await s.Owner.AddMemberAsync(s.CampaignId, second, CampaignScenario.PlayerRole);
        var hero = await CreateAsync(s.Player, s.CampaignId, new { name = "Heredado" });

        var moved = await PutOwnerAsync(s.Dm, hero.Id, new { ownerUserId = second.Id });

        Assert.Equal(second.Id, moved.OwnerUserId);
        Assert.Equal(HttpStatusCode.OK, (await second.Client.GetAsync(CharacterUrl(hero.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.GetAsync(CharacterUrl(hero.Id))).StatusCode);
    }

    [Fact]
    public async Task Owner_reassignment_rejects_dms_non_members_and_a_missing_owner()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await CreateAsync(s.Player, s.CampaignId, new { name = "Firme" });

        var toDm = await s.Dm.Client.PutAsJsonAsync(OwnerUrl(hero.Id), new { ownerUserId = s.Dm.Id });
        var toOwner = await s.Dm.Client.PutAsJsonAsync(OwnerUrl(hero.Id), new { ownerUserId = s.Owner.Id });
        var toOutsider = await s.Dm.Client.PutAsJsonAsync(OwnerUrl(hero.Id), new { ownerUserId = s.Outsider.Id });
        var missing = await s.Dm.Client.PutAsJsonAsync(OwnerUrl(hero.Id), new { });

        foreach (var response in new[] { toDm, toOwner, toOutsider, missing })
        {
            Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
            Assert.True((await response.ReadProblemAsync()).HasFieldError("ownerUserId"));
        }

        Assert.Equal(s.Player.Id, (await GetDetailAsync(s.Dm, hero.Id)).OwnerUserId);
    }

    [Fact]
    public async Task Player_cannot_reassign_a_character()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await CreateAsync(s.Player, s.CampaignId, new { name = "Mío" });

        var toNpc = await s.Player.Client.PutAsJsonAsync(OwnerUrl(hero.Id), new { ownerUserId = (Guid?)null });
        var outsider = await s.Outsider.Client.PutAsJsonAsync(OwnerUrl(hero.Id), new { ownerUserId = (Guid?)null });

        Assert.Equal(HttpStatusCode.Forbidden, toNpc.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, outsider.StatusCode);
        Assert.Equal(s.Player.Id, (await GetDetailAsync(s.Player, hero.Id)).OwnerUserId);
    }

    [Fact]
    public async Task Member_who_is_neither_owner_nor_dm_gets_403_on_the_detail()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Privado" });

        var asOther = await other.Client.GetAsync(CharacterUrl(character.Id));
        var asOutsider = await s.Outsider.Client.GetAsync(CharacterUrl(character.Id));

        Assert.Equal(HttpStatusCode.Forbidden, asOther.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, asOutsider.StatusCode);
    }

    [Fact]
    public async Task Summary_hides_hit_points_from_other_players()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Bruna" });
        await PatchSheetAsync(s.Player, character.Id, new
        {
            raceIndex = "human",
            classes = new[] { new { classIndex = "barbarian", level = 1 } },
            baseAbilities = new { str = 16, dex = 12, con = 14, @int = 8, wis = 10, cha = 10 },
            applyRacialBonuses = false,
        });
        await ActivateAsync(s.Dm, character.Id);

        var asOther = Assert.Single(await ListAsync(other, s.CampaignId));
        var asOwner = Assert.Single(await ListAsync(s.Player, s.CampaignId));
        var asDm = Assert.Single(await ListAsync(s.Dm, s.CampaignId));

        Assert.Null(asOther.HitPointsCurrent);
        Assert.Null(asOther.HitPointsMax);
        Assert.Equal("Human", asOther.RaceName);
        var characterClass = Assert.Single(asOther.Classes);
        Assert.Equal("Barbarian", characterClass.ClassName);
        Assert.Equal(1, asOther.Level);
        Assert.Equal(14, asOwner.HitPointsMax);
        Assert.Equal(14, asOwner.HitPointsCurrent);
        Assert.Equal(14, asDm.HitPointsMax);
    }
}
