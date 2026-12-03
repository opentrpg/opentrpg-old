using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Party;

public partial class PartyEndpointsTests
{
    [Fact]
    public async Task Damage_beyond_the_temporary_hit_points_lowers_the_current_ones()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Héroe");
        await AdjustAsync(s.Dm, s.CampaignId, new[] { new { characterId = hero.Id, temporaryHitPoints = 5 } });

        var party = await AdjustAsync(s.Dm, s.CampaignId, new[] { new { characterId = hero.Id, hitPointsDelta = -8 } });

        var member = Assert.Single(party.Characters);
        Assert.Equal((0, member.HitPointsMax - 3), (member.TemporaryHitPoints, member.HitPointsCurrent));

        var healed = Assert.Single((await AdjustAsync(s.Dm, s.CampaignId, new[] { new { characterId = hero.Id, hitPointsDelta = 100 } })).Characters);
        Assert.Equal(healed.HitPointsMax, healed.HitPointsCurrent);
    }

    [Fact]
    public async Task Hit_points_max_overrides_the_maximum_caps_the_current_and_zero_removes_it()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Héroe");
        var calculated = hero.Sheet.HitPointsMax;

        var raised = Assert.Single((await AdjustAsync(s.Dm, s.CampaignId, new[] { new { characterId = hero.Id, hitPointsMax = 50 } })).Characters);
        Assert.Equal((50, calculated), (raised.HitPointsMax, raised.HitPointsCurrent));
        var detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Equal(50, Assert.Single(detail.Overrides, o => o.Field == "hitPointsMax").Value);
        Assert.Contains("hitPointsMax", detail.Sheet.OverriddenFields);

        var lowered = Assert.Single((await AdjustAsync(s.Dm, s.CampaignId, new[] { new { characterId = hero.Id, hitPointsMax = 10 } })).Characters);
        Assert.Equal((10, 10), (lowered.HitPointsMax, lowered.HitPointsCurrent));

        var removed = Assert.Single((await AdjustAsync(s.Dm, s.CampaignId, new[] { new { characterId = hero.Id, hitPointsMax = 0 } })).Characters);
        Assert.Equal((calculated, 10), (removed.HitPointsMax, removed.HitPointsCurrent));
        Assert.DoesNotContain((await s.Player.GetCharacterAsync(hero.Id)).Overrides, o => o.Field == "hitPointsMax");
    }

    [Fact]
    public async Task Conditions_are_added_without_duplicates_and_removed_by_index()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Héroe");
        await AdjustAsync(s.Dm, s.CampaignId, new[]
        {
            new { characterId = hero.Id, addConditions = new[] { new { index = "poisoned", note = (string?)"Veneno de araña" }, new { index = "prone", note = (string?)null } } },
        });

        var party = await AdjustAsync(s.Dm, s.CampaignId, new[]
        {
            new
            {
                characterId = hero.Id,
                addConditions = new[] { new { index = "poisoned", note = (string?)"Otra" }, new { index = "blinded", note = (string?)null } },
                removeConditions = new[] { "prone" },
            },
        });

        var conditions = Assert.Single(party.Characters).Conditions;
        Assert.Equal(["poisoned", "blinded"], conditions.Select(c => c.Index));
        Assert.Equal("Veneno de araña", conditions[0].Note);
    }

    [Fact]
    public async Task Invalid_adjustments_are_rejected()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Héroe");
        var url = $"{PartyUrl(s.CampaignId)}/adjust";

        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.PostAsJsonAsync(url, new[] { new { characterId = hero.Id, hitPointsDelta = -1000 } })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.PostAsJsonAsync(url, new[] { new { characterId = hero.Id }, new { characterId = hero.Id } })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.PostAsJsonAsync(url, new[] { new { characterId = hero.Id, addConditions = new[] { new { index = " " } } } })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.PostAsJsonAsync(url, Array.Empty<object>())).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Dm.Client.PostAsJsonAsync(url, new[] { new { characterId = Guid.NewGuid(), hitPointsDelta = -1 } })).StatusCode);
    }
}
