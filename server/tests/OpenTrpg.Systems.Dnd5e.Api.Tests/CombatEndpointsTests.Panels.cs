using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public partial class CombatEndpointsTests
{
    [Fact]
    public async Task The_srd_barbarian_panel_comes_from_the_pack_and_rage_runs_through_the_generic_action()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var barbarian = await SetupAsync(s.Player, s.CampaignId, "barbarian", 9, new { str = 16, dex = 14, con = 16, @int = 8, wis = 10, cha = 10 });

        var panel = Assert.Single(barbarian.Combat.Panels);
        Assert.Equal(["rage", "reckless-attack", "rages", "brutal-critical"], panel.Rows.Select(r => r.Id));
        var rage = panel.Rows[0];
        Assert.Equal(("state", "bonus", "rage", true, false), (rage.Kind, rage.ActionKind, rage.Cost?.Resource, rage.Available, rage.Active));
        Assert.Equal((4, 0), (Uses(barbarian, "rage").Max, Uses(barbarian, "rage").Used));
        Assert.Equal(("boxes", 4, 0), (panel.Rows[2].Kind, panel.Rows[2].Uses!.Max, panel.Rows[2].Uses!.Used));
        Assert.Equal((4, 0), (rage.CostUses!.Max, rage.CostUses.Used));
        Assert.Equal("1+3", barbarian.Combat.Attacks[^1].Damage);
        Assert.Equal("1", panel.Rows[3].Values!["dice"]);

        var raged = await RunAsync(s.Player, barbarian.Id, new { classIndex = "barbarian", row = "rage" });
        Assert.Equal(1, Uses(raged.Character, "rage").Used);
        Assert.True(Assert.Single(raged.Character.Combat.Panels).Rows[0].Active);
        Assert.Equal(("state", true, null), (Assert.Single(raged.Results).Kind, raged.Results[0].Success, raged.Results[0].Dice));
        var unarmed = raged.Character.Combat.Attacks[^1];
        Assert.Equal("1+6", unarmed.Damage);
        Assert.Contains(unarmed.DamageBreakdown.Parts, p => p.Value == 3 && p.Label == "Rage" && p.Condition == "in melee and using Strength");
        Assert.Equal("in melee and using Strength", Assert.Single(rage.Effects!.Single(e => e.Kind == "state").Modifiers!).ConditionText);
        Assert.Equal((4, 1), (Assert.Single(raged.Character.Combat.Panels).Rows[0].CostUses!.Max, raged.Character.Combat.Panels[0].Rows[0].CostUses!.Used));

        var ended = await RunAsync(s.Player, barbarian.Id, new { classIndex = "barbarian", row = "rage", @params = new { end = true } });
        Assert.False(Assert.Single(ended.Character.Combat.Panels).Rows[0].Active);
        Assert.Equal("1+3", ended.Character.Combat.Attacks[^1].Damage);
        Assert.Equal(1, Uses(ended.Character, "rage").Used);

        var unknown = await s.Player.Client.PostAsJsonAsync(PanelUrl(barbarian.Id), new { classIndex = "barbarian", row = "flurry-of-blows" });
        Assert.Equal(HttpStatusCode.BadRequest, unknown.StatusCode);
    }

    [Fact]
    public async Task Second_wind_heals_by_the_rolled_value_within_its_expression()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var fighter = await SetupAsync(s.Player, s.CampaignId, "fighter", 5, new { str = 16, dex = 14, con = 14, @int = 8, wis = 10, cha = 10 });
        var row = Assert.Single(fighter.Combat.Panels).Rows.Single(r => r.Id == "second-wind");
        var heal = Assert.Single(row.Effects!);
        Assert.Equal(("1d10+5", 6, 15), (heal.Expr, heal.Min, heal.Max));

        var missing = await s.Player.Client.PostAsJsonAsync(PanelUrl(fighter.Id), new { classIndex = "fighter", row = "second-wind" });
        var outOfRange = await s.Player.Client.PostAsJsonAsync(PanelUrl(fighter.Id), new { classIndex = "fighter", row = "second-wind", @params = new { value = 3 } });
        Assert.Equal((HttpStatusCode.BadRequest, HttpStatusCode.BadRequest), (missing.StatusCode, outOfRange.StatusCode));

        var healed = await RunAsync(s.Player, fighter.Id, new { classIndex = "fighter", row = "second-wind", @params = new { value = 9 } });
        Assert.Equal(9, healed.Results.Single(r => r.Kind == "heal").Value);
        Assert.Equal(1, Uses(healed.Character, "second-wind").Used);
        Assert.Equal(["second-wind", "action-surge", "extra-attack"], Assert.Single(healed.Character.Combat.Panels).Rows.Select(r => r.Id));
    }

    [Fact]
    public async Task Monk_actions_spend_ki_and_show_the_martial_arts_die_and_save_dc()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var monk = await SetupAsync(s.Player, s.CampaignId, "monk", 5, new { str = 10, dex = 16, con = 12, @int = 8, wis = 14, cha = 10 });
        var rows = Assert.Single(monk.Combat.Panels).Rows;
        var die = rows.Single(r => r.Id == "martial-arts");
        Assert.Equal(("d6", "3"), (die.Die, die.Bonus));
        Assert.Equal("13", rows.Single(r => r.Id == "ki-save-dc").Values!["dc"]);
        Assert.Equal("10", rows.Single(r => r.Id == "unarmored-movement").Values!["speed"]);

        var flurry = await RunAsync(s.Player, monk.Id, new { classIndex = "monk", row = "flurry-of-blows" });
        var defense = await RunAsync(s.Player, monk.Id, new { classIndex = "monk", row = "patient-defense" });

        Assert.Empty(flurry.Results);
        Assert.Equal(2, Uses(defense.Character, "ki").Used);
        Assert.True(Assert.Single(defense.Character.Combat.Panels).Rows.Single(r => r.Id == "patient-defense").Active);
    }

    private static string PanelUrl(Guid id) => $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/class-actions";

    private static CharacterResourceDto Uses(CharacterDetailDto character, string key) => character.Resources.Single(r => r.Key == key);

    private static async Task<PanelActionResultDto> RunAsync(SignedInUser actor, Guid id, object body)
    {
        var response = await actor.Client.PostAsJsonAsync(PanelUrl(id), body);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<PanelActionResultDto>())!;
    }
}
