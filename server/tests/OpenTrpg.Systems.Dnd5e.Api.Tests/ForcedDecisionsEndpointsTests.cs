using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

[Collection(CatalogCollection.Name)]
public partial class ForcedDecisionsEndpointsTests(CatalogApiFactory factory)
{
    private static readonly object ClericScores = new { str = 10, dex = 10, con = 16, @int = 10, wis = 16, cha = 10 };

    [Fact]
    public async Task Damage_to_a_concentrating_cleric_returns_the_constitution_save_dc()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await ActiveAsync(s, "cleric", 10, ClericScores);
        await ConcentrateAsync(s.Player, cleric.Id, "bless");

        var heavy = await DamageAsync(s.Player, cleric.Id, 30);
        Assert.Equal((30, 15, false, "bless"), (heavy.Outcome.Damage, heavy.Outcome.ConcentrationCheckDc, heavy.Outcome.ConcentrationEnded, heavy.Outcome.ConcentratingOn));
        Assert.Equal("bless", heavy.Character.ConcentratingOnSpellIndex);
        Assert.Equal(heavy.Character.Sheet.HitPointsMax - 30, heavy.Character.HitPointsCurrent);

        var light = await DamageAsync(s.Player, cleric.Id, 8);
        Assert.Equal(10, light.Outcome.ConcentrationCheckDc);

        var ended = await ConcentrateAsync(s.Player, cleric.Id, null);
        Assert.Null(ended.ConcentratingOnSpellIndex);
        var noCheck = await DamageAsync(s.Player, cleric.Id, 8);
        Assert.Null(noCheck.Outcome.ConcentrationCheckDc);
    }

    [Fact]
    public async Task Dropping_to_0_hit_points_ends_the_concentration()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await ActiveAsync(s, "cleric", 1, ClericScores);
        await ConcentrateAsync(s.Player, cleric.Id, "bless");

        var result = await DamageAsync(s.Player, cleric.Id, 50);

        Assert.Equal((0, (int?)null, true), (result.Outcome.HitPointsCurrent, result.Outcome.ConcentrationCheckDc, result.Outcome.ConcentrationEnded));
        Assert.Null(result.Character.ConcentratingOnSpellIndex);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(DamageUrl(cleric.Id), new { amount = 0 })).StatusCode);
    }

    [Fact]
    public async Task Party_damage_reports_the_concentration_check_of_each_character()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await ActiveAsync(s, "cleric", 10, ClericScores);
        await ConcentrateAsync(s.Player, cleric.Id, "bless");

        var response = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/adjust", new[] { new { characterId = cleric.Id, hitPointsDelta = -30 } });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var party = (await response.Content.ReadFromJsonAsync<PartyDto>())!;
        var damage = Assert.Single(party.Damage);
        Assert.Equal((cleric.Id, 30, 15, false), (damage.CharacterId, damage.Damage, damage.ConcentrationCheckDc, damage.ConcentrationEnded));
    }

    [Fact]
    public async Task Natural_recovery_is_for_circle_of_the_land_druids_once_per_long_rest()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var land = await ActiveAsync(s, "druid", 4, ClericScores, subclass: "land");
        var plain = await ActiveAsync(s, "druid", 4, ClericScores);
        Assert.Contains(land.Resources, r => r is { Key: "natural-recovery", Max: 1, Recharge: "LongRest" });
        Assert.DoesNotContain(plain.Resources, r => r.Key == "natural-recovery");
        var panel = Assert.Single(land.Combat.Panels, p => p.ClassIndex == "druid");
        Assert.Equal(2, panel.Rows.Single(r => r.Id == "natural-recovery").Effects![0].Budget);

        foreach (var level in new[] { 1, 1, 2 })
        {
            Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(land.Id)}/spell-slots/{level}/spend", null)).StatusCode);
        }

        var excess = await s.Player.Client.PostAsJsonAsync(ActionUrl(land.Id), new { classIndex = "druid", row = "natural-recovery", @params = new { slotLevels = new[] { 2, 1 } } });
        var notLand = await s.Player.Client.PostAsJsonAsync(ActionUrl(plain.Id), new { classIndex = "druid", row = "natural-recovery", @params = new { slotLevels = new[] { 1 } } });
        var recovered = await s.Player.Client.PostAsJsonAsync(ActionUrl(land.Id), new { classIndex = "druid", row = "natural-recovery", @params = new { slotLevels = new[] { 1, 1 } } });
        var again = await s.Player.Client.PostAsJsonAsync(ActionUrl(land.Id), new { classIndex = "druid", row = "natural-recovery", @params = new { slotLevels = new[] { 2 } } });

        Assert.Equal(HttpStatusCode.BadRequest, excess.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, notLand.StatusCode);
        Assert.Equal(HttpStatusCode.OK, recovered.StatusCode);
        var detail = (await recovered.Content.ReadFromJsonAsync<PanelActionResultDto>())!.Character;
        Assert.Equal([(1, 0), (2, 1)], detail.Combat.SpellSlots.Where(x => x.Level <= 2).Select(x => (x.Level, x.Used)));
        Assert.Equal(1, detail.Resources.Single(r => r.Key == "natural-recovery").Used);
        Assert.Equal(HttpStatusCode.BadRequest, again.StatusCode);
    }

    private static string DamageUrl(Guid id) => $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/damage";

    private static string ActionUrl(Guid id) => $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/class-actions";

    private static async Task<CharacterDetailDto> ActiveAsync(CampaignScenario s, string classIndex, int level, object scores, string? subclass = null, bool grant = false)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, classIndex);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex, subclassIndex = subclass, level } },
            baseAbilities = scores,
            applyRacialBonuses = false,
        });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(character.Id)).StatusCode);
        if (grant)
        {
            Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { character.Id } })).StatusCode);
        }

        return await s.Player.GetCharacterAsync(character.Id);
    }

    private static async Task<CharacterDetailDto> ConcentrateAsync(SignedInUser actor, Guid id, string? spellIndex)
    {
        var response = await actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/concentration", new { spellIndex });
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static async Task<DamageResultDto> DamageAsync(SignedInUser actor, Guid id, int amount)
    {
        var response = await actor.Client.PostAsJsonAsync(DamageUrl(id), new { amount });
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<DamageResultDto>())!;
    }
}
