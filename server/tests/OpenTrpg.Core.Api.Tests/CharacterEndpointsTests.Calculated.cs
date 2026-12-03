using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Core.Api.Tests;

public partial class CharacterEndpointsTests
{
    [Fact]
    public async Task Barbarian_level_3_has_three_rages()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Furia" });

        var detail = await PatchSheetAsync(s.Player, character.Id, new { classes = new[] { new { classIndex = "barbarian", level = 3 } } });

        var rage = Assert.Single(detail.Resources, r => r.Key == "rage");
        Assert.Equal(3, rage.Max);
        Assert.True(rage.IsAuto);
        Assert.Equal("LongRest", rage.Recharge);
    }

    [Fact]
    public async Task Wizard_level_5_has_slots_4_3_2_and_spell_names()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Maga" });
        await PatchSheetAsync(s.Player, character.Id, Wizard5);

        var detail = await PatchSheetAsync(s.Player, character.Id, new
        {
            spells = new[]
            {
                new { spellIndex = "magic-missile", classIndex = "wizard", isPrepared = true, alwaysPrepared = false },
                new { spellIndex = "fire-bolt", classIndex = "wizard", isPrepared = false, alwaysPrepared = false },
            },
        });

        Assert.Equal([1, 2, 3], detail.SpellSlots.Select(x => x.Level));
        Assert.Equal([4, 3, 2], detail.SpellSlots.Select(x => x.Max));
        var casting = Assert.Single(detail.Sheet.Spellcasting);
        Assert.Equal(15, casting.SaveDc);
        Assert.Equal(7, casting.AttackBonus);
        var missile = Assert.Single(detail.Spells, x => x.SpellIndex == "magic-missile");
        Assert.Equal("Magic Missile", missile.SpellName);
        Assert.Equal(1, missile.SpellLevel);
        Assert.Equal(0, Assert.Single(detail.Spells, x => x.SpellIndex == "fire-bolt").SpellLevel);
    }

    [Fact]
    public async Task Unknown_spell_is_rejected()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Maga" });

        var response = await s.Player.Client.PatchAsJsonAsync(SheetUrl(character.Id), new
        {
            spells = new[] { new { spellIndex = "not-a-spell", classIndex = "wizard", isPrepared = true } },
        });

        Assert.True((await response.ReadProblemAsync()).HasFieldError("spells"));
    }

    [Fact]
    public async Task Warlock_level_3_has_two_pact_slots_as_level_0()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Brujo" });

        var detail = await PatchSheetAsync(s.Player, character.Id, new { classes = new[] { new { classIndex = "warlock", level = 3 } } });

        var pact = Assert.Single(detail.SpellSlots);
        Assert.Equal(0, pact.Level);
        Assert.Equal(2, pact.Max);
        Assert.Equal(2, detail.Sheet.PactSlotLevel);

        var spent = await PostAsync(s.Player, $"{Dnd5eCharacterUrl(character.Id)}/spell-slots/0/spend", new { amount = 2 });
        Assert.Equal(2, Assert.Single(spent.SpellSlots).Used);
        var rested = await PostAsync(s.Dm, $"{Dnd5eCharacterUrl(character.Id)}/rest/short", new { hitDice = new Dictionary<string, int>() });
        Assert.Equal(0, Assert.Single(rested.SpellSlots).Used);
    }

    [Fact]
    public async Task Spending_a_slot_without_any_left_returns_400()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Maga" });
        await PatchSheetAsync(s.Player, character.Id, Wizard5);

        var spent = await PostAsync(s.Player, $"{Dnd5eCharacterUrl(character.Id)}/spell-slots/3/spend", new { amount = 2 });
        Assert.Equal(2, Assert.Single(spent.SpellSlots, x => x.Level == 3).Used);

        var none = await s.Player.Client.PostAsync($"{Dnd5eCharacterUrl(character.Id)}/spell-slots/3/spend", null);
        var noSlotsOfLevel = await s.Player.Client.PostAsJsonAsync($"{Dnd5eCharacterUrl(character.Id)}/spell-slots/4/spend", new { amount = 1 });

        Assert.Equal(HttpStatusCode.BadRequest, none.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, noSlotsOfLevel.StatusCode);
    }

    [Fact]
    public async Task Long_rest_restores_hit_points_and_slots()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Cansada" });
        await PatchSheetAsync(s.Player, character.Id, Wizard5);
        var active = await ActivateAsync(s.Dm, character.Id);
        var max = active.Sheet.HitPointsMax;

        var hurt = await PatchCombatAsync(s.Player, character.Id, new { hitPointsCurrent = 3, temporaryHitPoints = 4, exhaustionLevel = 2, deathSaveFailures = 1 });
        Assert.Equal(3, hurt.HitPointsCurrent);
        await PostAsync(s.Player, $"{Dnd5eCharacterUrl(character.Id)}/spell-slots/1/spend", new { amount = 3 });
        await PostAsync(s.Player, $"{Dnd5eCharacterUrl(character.Id)}/concentration", new { spellIndex = "shield" });

        var rested = await PostAsync(s.Dm, $"{Dnd5eCharacterUrl(character.Id)}/rest/long", null);

        Assert.Equal(max, rested.HitPointsCurrent);
        Assert.Equal(4, rested.TemporaryHitPoints);
        Assert.Equal(1, rested.ExhaustionLevel);
        Assert.Equal(0, rested.DeathSaveFailures);
        Assert.Null(rested.ConcentratingOnSpellIndex);
        Assert.All(rested.SpellSlots, x => Assert.Equal(0, x.Used));
    }
}
