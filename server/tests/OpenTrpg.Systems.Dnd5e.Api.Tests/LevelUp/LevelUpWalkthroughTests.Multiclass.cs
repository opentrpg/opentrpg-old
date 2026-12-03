using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.LevelUp;

public partial class LevelUpWalkthroughTests
{
    [Theory]
    [InlineData("bard", 2, 4, "spells-known")]
    [InlineData("cleric", 3, 0, null)]
    [InlineData("druid", 2, 0, null)]
    [InlineData("sorcerer", 4, 2, "spells-known")]
    [InlineData("warlock", 2, 2, "spells-known")]
    [InlineData("wizard", 3, 6, "spellbook")]
    public async Task Multiclassing_into_a_caster_asks_for_its_level_1_cantrips_and_spells(string classIndex, int cantrips, int spells, string? spellsKey)
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await CreateAsync(s, "fighter", scores: new { str = 16, dex = 14, con = 14, @int = 14, wis = 14, cha = 14 });
        await GrantAsync(s, hero.Id);

        var plan = await PlanAsync(s.Player, hero.Id, classIndex);

        Assert.Equal((classIndex, 1), (plan.ClassIndex, plan.ClassLevel));
        var cantripChoice = Assert.Single(plan.Choices, c => c.Key == "cantrips");
        Assert.Equal(("CantripsKnown", cantrips, cantrips), (cantripChoice.Kind, cantripChoice.Choose, cantripChoice.Required));
        Assert.All(cantripChoice.Options, o => Assert.Equal(0, o.SpellLevel));
        Assert.NotEmpty(cantripChoice.Options);
        if (spellsKey is null)
        {
            Assert.DoesNotContain(plan.Choices, c => c.Kind is "SpellsKnown" or "SpellbookSpells");
        }
        else
        {
            var spellChoice = Assert.Single(plan.Choices, c => c.Key == spellsKey);
            Assert.Equal((spells, spells), (spellChoice.Choose, spellChoice.Required));
            Assert.All(spellChoice.Options, o => Assert.Equal(1, o.SpellLevel));
        }

        var after = await ApplyAsync(s.Player, hero.Id, new { classIndex, hitPointsRolled = 1, choices = Answers(plan, hero, null) });

        Assert.Equal(cantrips, after.Spells.Count(sp => sp.ClassIndex == classIndex && sp.SpellLevel == 0));
        Assert.Equal(spells, after.Spells.Count(sp => sp.ClassIndex == classIndex && sp.SpellLevel > 0 && !sp.AlwaysPrepared));
    }

    [Fact]
    public async Task A_sorcerer_that_takes_its_origin_late_also_picks_the_draconic_ancestor()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await CreateAsync(s, "sorcerer");
        await GrantAsync(s, hero.Id);

        var plan = await PlanAsync(s.Player, hero.Id);

        var subclass = Assert.Single(plan.Choices, c => c.Kind == "Subclass");
        Assert.Contains(subclass.Options, o => o.Index == "draconic");
        var ancestor = Assert.Single(plan.Choices, c => c.Key == "dragon-ancestor");
        Assert.Equal(("draconic", 1, 1), (ancestor.SubclassIndex, ancestor.Choose, ancestor.Required));
    }

    [Fact]
    public async Task A_draconic_sorcerer_created_with_its_origin_picks_the_ancestor_at_the_next_level_and_only_once()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, "sorcerer");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "sorcerer", subclassIndex = "draconic", level = 1 } },
            baseAbilities = new { str = 10, dex = 10, con = 10, @int = 10, wis = 10, cha = 16 },
            applyRacialBonuses = false,
        });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(character.Id)).StatusCode);
        await GrantAsync(s, character.Id);
        var hero = await s.Player.GetCharacterAsync(character.Id);

        var plan = await PlanAsync(s.Player, hero.Id);

        Assert.DoesNotContain(plan.Choices, c => c.Kind == "Subclass");
        var ancestor = Assert.Single(plan.Choices, c => c.Key == "dragon-ancestor");
        Assert.Equal(("draconic", 1, 1), (ancestor.SubclassIndex, ancestor.Choose, ancestor.Required));

        hero = await ApplyAsync(s.Player, hero.Id, new { hitPointsRolled = 1, choices = Answers(plan, hero, "draconic") });
        Assert.Contains(hero.Choices, c => c.Key == "dragon-ancestor");

        await GrantAsync(s, hero.Id);
        Assert.DoesNotContain((await PlanAsync(s.Player, hero.Id)).Choices, c => c.Key == "dragon-ancestor");
    }

    [Fact]
    public async Task A_choice_without_eligible_options_stays_in_the_plan_with_a_warning()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await CreateAsync(s, "rogue", level: 5, skills: []);
        await GrantAsync(s, hero.Id);

        var plan = await PlanAsync(s.Player, hero.Id);

        var expertise = Assert.Single(plan.Choices, c => c.Key == "expertise");
        Assert.Equal("thieves-tools", Assert.Single(hero.System().Choices, c => c.Key == "expertise").Selected.Single().Index);
        Assert.Equal((2, 0), (expertise.Choose, expertise.Required));
        Assert.Empty(expertise.Options);
        Assert.NotNull(expertise.Warning);
        Assert.Contains("No option meets", expertise.Warning, StringComparison.OrdinalIgnoreCase);
    }
}
