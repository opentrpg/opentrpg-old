using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public partial class CombatEndpointsTests
{
    [Fact]
    public async Task Sorcerer_flexible_casting_converts_between_slots_and_sorcery_points()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var sorcerer = await SetupAsync(s.Player, s.CampaignId, "sorcerer", 5, new { str = 8, dex = 14, con = 14, @int = 10, wis = 10, cha = 16 });
        var rows = Assert.Single(sorcerer.Combat.Panels).Rows;
        Assert.Equal(["sorcery-points", "create-spell-slot", "convert-spell-slot", "metamagic"], rows.Select(r => r.Id).Take(4));
        Assert.Equal(5, rows[0].Uses!.Max);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(sorcerer.Id)}/spell-slots/2/spend", null)).StatusCode);

        var created = await RunAsync(s.Player, sorcerer.Id, new { classIndex = "sorcerer", row = "create-spell-slot", @params = new { slotLevel = 2 } });
        var tooHigh = await s.Player.Client.PostAsJsonAsync(PanelUrl(sorcerer.Id), new { classIndex = "sorcerer", row = "create-spell-slot", @params = new { slotLevel = 6 } });
        var converted = await RunAsync(s.Player, sorcerer.Id, new { classIndex = "sorcerer", row = "convert-spell-slot", @params = new { slotLevel = 1 } });

        Assert.Equal((3, 0), (Uses(created.Character, "sorcery-points").Used, created.Character.Combat.SpellSlots.Single(x => x.Level == 2).Used));
        Assert.Equal(HttpStatusCode.BadRequest, tooHigh.StatusCode);
        Assert.Equal((2, 1), (Uses(converted.Character, "sorcery-points").Used, converted.Character.Combat.SpellSlots.Single(x => x.Level == 1).Used));
    }

    [Fact]
    public async Task Rogue_bard_and_warlock_rows_resolve_dice_and_level_values_from_the_pack()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var scores = new { str = 10, dex = 16, con = 12, @int = 10, wis = 10, cha = 16 };
        var rogue = await SetupAsync(s.Player, s.CampaignId, "rogue", 5, scores);
        var bard = await SetupAsync(s.Player, s.CampaignId, "bard", 5, scores);
        var warlock = await SetupAsync(s.Player, s.CampaignId, "warlock", 11, scores);
        warlock = await PatchSheetAsync(s.Player, warlock.Id, new { classes = new[] { new { classIndex = "warlock", level = 11, subclassIndex = "fiend" } } });

        var rogueRows = Assert.Single(rogue.Combat.Panels).Rows;
        var sneak = rogueRows.Single(r => r.Id == "sneak-attack");
        Assert.Equal(("3d6", true), (sneak.Die, sneak.Crit));
        Assert.Equal(["sneak-attack-used", "sneak-attack", "cunning-action", "uncanny-dodge"], rogueRows.Select(r => r.Id));
        var bardRows = Assert.Single(bard.Combat.Panels).Rows;
        var inspiration = bardRows.Single(r => r.Id == "bardic-inspiration");
        Assert.Equal(("boxes", "1d8", 3), (inspiration.Kind, inspiration.Die, inspiration.Uses!.Max));
        Assert.Equal("d6", bardRows.Single(r => r.Id == "song-of-rest").Die);
        var warlockRows = Assert.Single(warlock.Combat.Panels).Rows;
        Assert.Equal("5", warlockRows.Single(r => r.Id == "eldritch-invocations").Values!["known"]);
        Assert.Equal("6", warlockRows.Single(r => r.Id == "mystic-arcanum").Values!["spell-level"]);
        Assert.Equal("14", warlockRows.Single(r => r.Id == "dark-ones-blessing").Values!["temporary-hit-points"]);
        Assert.NotNull(warlockRows.Single(r => r.Id == "eldritch-invocations").Items);

        var inspired = await RunAsync(s.Player, bard.Id, new { classIndex = "bard", row = "bardic-inspiration" });
        Assert.Equal(("boxes", 1, "1d8"), (Assert.Single(inspired.Results).Kind, inspired.Results[0].Value, inspired.Results[0].Dice));
        Assert.Equal(1, Assert.Single(inspired.Character.Combat.Panels).Rows.Single(r => r.Id == "bardic-inspiration").Uses!.Used);
        var song = await s.Player.Client.PostAsJsonAsync(PanelUrl(bard.Id), new { classIndex = "bard", row = "song-of-rest" });
        Assert.Equal(HttpStatusCode.BadRequest, song.StatusCode);
    }

    [Fact]
    public async Task Wizard_arcane_recovery_and_ranger_hunters_mark_run_through_the_generic_action()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var wizard = await SetupAsync(s.Player, s.CampaignId, "wizard", 5, new { str = 8, dex = 14, con = 12, @int = 18, wis = 10, cha = 10 });
        var ranger = await SetupAsync(s.Player, s.CampaignId, "ranger", 5, new { str = 12, dex = 16, con = 12, @int = 10, wis = 14, cha = 8 });
        Assert.Equal(3, Assert.Single(Assert.Single(wizard.Combat.Panels).Rows[0].Effects!).Budget);
        foreach (var level in new[] { 1, 3 })
        {
            Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(wizard.Id)}/spell-slots/{level}/spend", null)).StatusCode);
        }

        wizard = await PatchSheetAsync(s.Player, wizard.Id, new
        {
            spells = new[]
            {
                new { spellIndex = "magic-missile", classIndex = "wizard", isPrepared = true },
                new { spellIndex = "sleep", classIndex = "wizard", isPrepared = false },
            },
        });
        var spellbook = Assert.Single(wizard.Combat.Panels).Rows.Single(r => r.Id == "spellbook").Items!;
        Assert.Equal([("magic-missile", true), ("sleep", false)], spellbook.Select(i => (i.Id, i.Prepared == true)).OrderBy(i => i.Id));

        var recovered = await RunAsync(s.Player, wizard.Id, new { classIndex = "wizard", row = "arcane-recovery", @params = new { slotLevels = new[] { 3 } } });
        var again = await s.Player.Client.PostAsJsonAsync(PanelUrl(wizard.Id), new { classIndex = "wizard", row = "arcane-recovery", @params = new { slotLevels = new[] { 1 } } });
        var marked = await RunAsync(s.Player, ranger.Id, new { classIndex = "ranger", row = "hunters-mark", @params = new { name = "Ogre" } });
        var unmarked = await RunAsync(s.Player, ranger.Id, new { classIndex = "ranger", row = "hunters-mark", @params = new { end = true } });

        Assert.Equal([(1, 1), (2, 0), (3, 0)], recovered.Character.Combat.SpellSlots.Select(x => (x.Level, x.Used)));
        Assert.Equal(HttpStatusCode.BadRequest, again.StatusCode);
        Assert.All(marked.Results, r => Assert.True(r.Success));
        Assert.Equal("Ogre", marked.Character.Combat.Panels[0].Rows.Single(r => r.Id == "hunters-mark").TargetName);
        Assert.True(Assert.Single(marked.Character.Combat.Panels).Rows.Single(r => r.Id == "hunters-mark").Active);
        Assert.False(Assert.Single(ranger.Combat.Panels).Rows.Single(r => r.Id == "hunters-mark").Active);
        Assert.Equal("1d6", Assert.Single(Assert.Single(ranger.Combat.Panels).Rows.Single(r => r.Id == "hunters-mark").Effects!.Where(e => e.Kind == "concentrate")).Dice);
        Assert.Equal("hunters-mark", marked.Character.ConcentratingOnSpellIndex);
        Assert.Contains(unmarked.Results, r => r is { Kind: "concentrate", Success: false });
        Assert.False(Assert.Single(unmarked.Character.Combat.Panels).Rows.Single(r => r.Id == "hunters-mark").Active);
        Assert.Null(unmarked.Character.ConcentratingOnSpellIndex);
        Assert.Equal("1", Assert.Single(marked.Character.Combat.Panels).Rows.Single(r => r.Id == "favored-enemy").Values!["count"]);
    }
}
