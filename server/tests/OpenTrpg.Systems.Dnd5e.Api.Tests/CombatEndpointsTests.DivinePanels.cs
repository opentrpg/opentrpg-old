using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public partial class CombatEndpointsTests
{
    [Fact]
    public async Task Paladin_lay_on_hands_pool_and_divine_smite_run_from_the_pack_panel()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var paladin = await SetupAsync(s.Player, s.CampaignId, "paladin", 11, new { str = 16, dex = 10, con = 10, @int = 8, wis = 10, cha = 14 });
        var rows = Assert.Single(paladin.Combat.Panels).Rows;
        Assert.Equal(
            ["lay-on-hands", "divine-smite", "divine-sense", "channel-divinity", "aura-of-protection", "aura-of-courage", "improved-divine-smite"],
            rows.Select(r => r.Id));
        Assert.Equal(("2", "10"), (rows.Single(r => r.Id == "aura-of-protection").Values!["bonus"], rows.Single(r => r.Id == "aura-of-protection").Values!["range"]));
        Assert.Equal(("boxes", 3), (rows.Single(r => r.Id == "divine-sense").Kind, rows.Single(r => r.Id == "divine-sense").Uses!.Max));
        var hurt = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(paladin.Id)}/combat", new { hitPointsCurrent = 4 });
        Assert.Equal(HttpStatusCode.OK, hurt.StatusCode);

        var healed = await RunAsync(s.Player, paladin.Id, new { classIndex = "paladin", row = "lay-on-hands", @params = new { amount = 3, target = "self" } });
        var ally = await s.Player.CreateCharacterAsync(s.CampaignId, "fighter");
        var other = await RunAsync(s.Player, paladin.Id, new { classIndex = "paladin", row = "lay-on-hands", @params = new { amount = 50, target = "other", targetCharacterId = ally.Id } });
        var stranger = await s.Player.Client.PostAsJsonAsync(PanelUrl(paladin.Id), new { classIndex = "paladin", row = "lay-on-hands", @params = new { amount = 1, target = "other", targetCharacterId = Guid.NewGuid() } });
        var tooMuch = await s.Player.Client.PostAsJsonAsync(PanelUrl(paladin.Id), new { classIndex = "paladin", row = "lay-on-hands", @params = new { amount = 5 } });
        var smite = await RunAsync(s.Player, paladin.Id, new { classIndex = "paladin", row = "divine-smite", @params = new { slotLevel = 3 } });

        Assert.Equal(7, healed.Character.HitPointsCurrent);
        Assert.Equal((55, 53), (Uses(other.Character, "lay-on-hands").Max, Uses(other.Character, "lay-on-hands").Used));
        Assert.Equal(ally.Id, Assert.Single(other.Results).TargetCharacterId);
        Assert.Equal((HttpStatusCode.BadRequest, HttpStatusCode.BadRequest), (tooMuch.StatusCode, stranger.StatusCode));
        Assert.Equal("4d8", Assert.Single(smite.Results).Dice);
        Assert.Equal(1, smite.Character.Combat.SpellSlots.Single(x => x.Level == 3).Used);
    }

    [Fact]
    public async Task Healing_another_character_without_target_other_says_what_is_missing()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var paladin = await SetupAsync(s.Player, s.CampaignId, "paladin", 2, new { str = 16, dex = 10, con = 10, @int = 8, wis = 10, cha = 14 });
        var ally = await s.Player.CreateCharacterAsync(s.CampaignId, "fighter");

        var response = await s.Player.Client.PostAsJsonAsync(PanelUrl(paladin.Id), new { classIndex = "paladin", row = "lay-on-hands", @params = new { amount = 1, targetCharacterId = ally.Id } });
        var detail = (await response.ReadProblemAsync()).GetProperty("detail").GetString();

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Equal("To act on another character, set target to \"other\".", detail);
    }

    [Fact]
    public async Task Cleric_divine_intervention_compares_the_roll_until_it_succeeds_automatically()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await SetupAsync(s.Player, s.CampaignId, "cleric", 10, new { str = 10, dex = 10, con = 12, @int = 8, wis = 16, cha = 10 });
        cleric = await PatchSheetAsync(s.Player, cleric.Id, new { classes = new[] { new { classIndex = "cleric", level = 10, subclassIndex = "life" } } });
        var rows = Assert.Single(cleric.Combat.Panels).Rows;
        Assert.Equal("1", rows.Single(r => r.Id == "destroy-undead").Values!["cr"]);
        Assert.Equal(("50", "other"), (Assert.Single(rows.Single(r => r.Id == "preserve-life").Effects!).Expr, rows.Single(r => r.Id == "preserve-life").Effects![0].Target));

        var hit = await RunAsync(s.Player, cleric.Id, new { classIndex = "cleric", row = "divine-intervention", @params = new { value = 7 } });
        var miss = await RunAsync(s.Player, cleric.Id, new { classIndex = "cleric", row = "divine-intervention", @params = new { value = 50 } });
        var preserved = await RunAsync(s.Player, cleric.Id, new { classIndex = "cleric", row = "preserve-life" });
        Assert.Equal((true, false), (Assert.Single(hit.Results).Success, Assert.Single(miss.Results).Success));
        Assert.Equal((50, 1), (Assert.Single(preserved.Results).Value, Uses(preserved.Character, "channel-divinity").Used));

        var high = await PatchSheetAsync(s.Player, cleric.Id, new { classes = new[] { new { classIndex = "cleric", level = 20, subclassIndex = "life" } } });
        var ids = Assert.Single(high.Combat.Panels).Rows.Select(r => r.Id).ToList();
        Assert.DoesNotContain("divine-intervention", ids);
        Assert.Contains("divine-intervention-improvement", ids);
    }

    [Fact]
    public async Task Druid_wild_shape_limits_and_natural_recovery_come_from_the_pack_panel()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var druid = await SetupAsync(s.Player, s.CampaignId, "druid", 5, new { str = 10, dex = 12, con = 12, @int = 8, wis = 16, cha = 10 });
        druid = await PatchSheetAsync(s.Player, druid.Id, new { classes = new[] { new { classIndex = "druid", level = 5, subclassIndex = "land" } } });
        var rows = Assert.Single(druid.Combat.Panels).Rows;
        var forms = rows.Single(r => r.Id == "wild-shape-forms").Values!;
        Assert.Equal(("1/2", "1", "0", "2"), (forms["max-cr"], forms["swim"], forms["fly"], forms["hours"]));
        Assert.Equal(3, Assert.Single(rows.Single(r => r.Id == "natural-recovery").Effects!).Budget);
        var beasts = rows.Single(r => r.Id == "wild-shape-forms").Items!;
        Assert.NotEmpty(beasts);
        Assert.Contains(beasts, b => b.Detail == "1/2");
        Assert.DoesNotContain(beasts, b => b.Detail == "1");

        var shaped = await RunAsync(s.Player, druid.Id, new { classIndex = "druid", row = "wild-shape" });
        Assert.True(Assert.Single(shaped.Character.Combat.Panels).Rows.Single(r => r.Id == "wild-shape").Active);
        Assert.Equal(1, Uses(shaped.Character, "wild-shape").Used);
        foreach (var level in new[] { 1, 2, 3 })
        {
            Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(druid.Id)}/spell-slots/{level}/spend", null)).StatusCode);
        }

        var excess = await s.Player.Client.PostAsJsonAsync(PanelUrl(druid.Id), new { classIndex = "druid", row = "natural-recovery", @params = new { slotLevels = new[] { 3, 1 } } });
        var recovered = await RunAsync(s.Player, druid.Id, new { classIndex = "druid", row = "natural-recovery", @params = new { slotLevels = new[] { 2, 1 } } });
        var again = await s.Player.Client.PostAsJsonAsync(PanelUrl(druid.Id), new { classIndex = "druid", row = "natural-recovery", @params = new { slotLevels = new[] { 3 } } });

        Assert.Equal(HttpStatusCode.BadRequest, excess.StatusCode);
        Assert.Equal([(1, 0), (2, 0), (3, 1)], recovered.Character.Combat.SpellSlots.Select(x => (x.Level, x.Used)));
        Assert.Equal(HttpStatusCode.BadRequest, again.StatusCode);
    }
}
