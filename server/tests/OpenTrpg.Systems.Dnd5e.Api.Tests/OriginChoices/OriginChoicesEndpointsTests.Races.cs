using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.OriginChoices;

public partial class OriginChoicesEndpointsTests
{
    [Fact]
    public async Task A_dragonborn_asks_for_its_ancestry_and_gets_the_resistance_and_breath_weapon()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await DraftAsync(s, "dragonborn", null, "barbarian");

        var plan = await OriginAsync(s.Player, hero.Id);
        var ancestry = Assert.Single(plan.Choices, c => c.Required > 0);
        Assert.Equal(("race.trait.draconic-ancestry", "TraitOption", 1), (ancestry.Key, ancestry.Kind, ancestry.Required));
        Assert.Equal("fire", Assert.Single(ancestry.Options, o => o.Index == "draconic-ancestry-red").DamageType);
        Assert.Empty((await s.Player.GetCharacterAsync(hero.Id)).Sheet.Resistances);

        await SaveOkAsync(s.Player, hero.Id, new { key = "race.trait.draconic-ancestry", selected = new[] { "draconic-ancestry-red" } });

        var sheet = (await s.Player.GetCharacterAsync(hero.Id)).Sheet;
        var resistance = Assert.Single(sheet.Resistances);
        Assert.Equal(("fire", "race", "Draconic Ancestry (Red)"), (resistance.DamageType, resistance.Source, resistance.Label));
        var breath = sheet.BreathWeapon!;
        Assert.Equal(("fire", "2d6", "dex", "15 ft. cone"), (breath.DamageType, breath.Dice, breath.SaveAbility, breath.Area));
        Assert.Equal(8 + 2 + 2, breath.Dc);
        Assert.Equal(breath.Dc, sheet.Breakdowns["breathWeapon.dc"].Total);
    }

    [Fact]
    public async Task A_high_elf_asks_for_a_wizard_cantrip_that_is_always_prepared()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await DraftAsync(s, "elf", "high-elf", "barbarian");

        var plan = await OriginAsync(s.Player, hero.Id);
        var cantrip = Assert.Single(plan.Choices, c => c.Key == "race.subrace.cantrip");
        Assert.Equal(("Cantrip", "subrace", 1), (cantrip.Kind, cantrip.Source, cantrip.Required));
        Assert.Contains(cantrip.Options, o => o.Index == "mage-hand");
        Assert.DoesNotContain(cantrip.Options, o => o.Index == "sacred-flame");
        Assert.Single(plan.Choices, c => c.Key == "race.subrace.languages.extra-language");

        var notInList = await SaveAsync(s.Player, hero.Id, new { key = "race.subrace.cantrip", selected = new[] { "sacred-flame" } });
        Assert.Equal(HttpStatusCode.BadRequest, notInList.StatusCode);
        Assert.True((await SaveOkAsync(s.Player, hero.Id, new { key = "race.subrace.cantrip", selected = new[] { "mage-hand" } })).Complete);

        var detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Contains(detail.Spells, sp => sp is { SpellIndex: "mage-hand", ClassIndex: "race", AlwaysPrepared: true });

        await PatchSheetAsync(s.Player, hero.Id, new { raceIndex = "human", subraceIndex = "" });
        var human = await s.Player.GetCharacterAsync(hero.Id);
        Assert.DoesNotContain(human.Spells, sp => sp.SpellIndex == "mage-hand");
        Assert.DoesNotContain(human.Choices, c => c.Key.StartsWith("race.", StringComparison.Ordinal));
    }

    [Fact]
    public async Task A_human_asks_for_nothing_and_can_be_activated()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await DraftAsync(s, "human", null, "barbarian");

        var plan = await OriginAsync(s.Player, hero.Id);

        Assert.True(plan.Complete);
        Assert.DoesNotContain(plan.Choices, c => c.Required > 0);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsync($"{ItemTestHelpers.CharacterUrl(hero.Id)}/activate", null)).StatusCode);
    }
}
