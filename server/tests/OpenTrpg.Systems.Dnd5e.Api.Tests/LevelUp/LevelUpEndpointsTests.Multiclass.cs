using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.LevelUp;

public partial class LevelUpEndpointsTests
{
    [Fact]
    public async Task Multiclassing_into_wizard_needs_intelligence_13()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveAsync(s, "fighter", 2, new { str = 16, dex = 12, con = 14, @int = 12, wis = 10, cha = 10 });

        var plan = await PlanAsync(s.Player, hero.Id, "wizard");

        var wizard = Assert.Single(plan.Classes, c => c.ClassIndex == "wizard");
        Assert.Equal((false, true, 6), (wizard.Allowed, wizard.IsNew, wizard.HitDie));
        Assert.Contains("Intelligence 13", wizard.Reason);
        Assert.True(Assert.Single(plan.Classes, c => c.ClassIndex == "fighter").Allowed);
        Assert.True(Assert.Single(plan.Classes, c => c.ClassIndex == "barbarian").Allowed);
        Assert.Contains("Dexterity 13", Assert.Single(plan.Classes, c => c.ClassIndex == "rogue").Reason);

        var response = await PostAsync(s.Player, hero.Id, new { classIndex = "wizard", hitPointsRolled = 4, choices = Array.Empty<object>() });
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task Multiclassing_into_rogue_adds_the_class_its_proficiencies_and_expertise()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveAsync(s, "fighter", 2, new { str = 16, dex = 14, con = 14, @int = 10, wis = 10, cha = 10 }, skills: ["athletics", "perception"]);

        var plan = await PlanAsync(s.Player, hero.Id, "rogue");
        var expertise = Assert.Single(plan.Choices, c => c.Key == "expertise");
        Assert.Equal(["athletics", "perception"], expertise.Options.Where(o => o.Requires is null).Select(o => o.Index).Order());

        var keys = plan.Choices.Select(c => c.Key).ToList();
        Assert.True(keys.IndexOf("multiclass-skill") < keys.IndexOf("expertise"));
        var stealth = expertise.Options.Single(o => o.Index == "stealth");
        Assert.Equal(("multiclass-skill", "stealth"), (stealth.Requires!.ChoiceKey, stealth.Requires.Index));

        var skill = Assert.Single(plan.Choices, c => c.Key == "multiclass-skill");
        Assert.Equal(("Skill", 1), (skill.Kind, skill.Required));
        Assert.Contains(skill.Options, o => o.Index == "stealth");
        Assert.DoesNotContain(skill.Options, o => o.Index is "perception" or "athletics" or "arcana");

        var missing = await PostAsync(s.Player, hero.Id, new
        {
            classIndex = "rogue",
            hitPointsRolled = 8,
            choices = new object[] { new { key = "expertise", selected = new[] { "athletics", "perception" } } },
        });
        Assert.Equal(HttpStatusCode.BadRequest, missing.StatusCode);

        var after = await ApplyAsync(s.Player, hero.Id, new
        {
            classIndex = "rogue",
            hitPointsRolled = 8,
            choices = new object[]
            {
                new { key = "expertise", selected = new[] { "athletics", "perception" } },
                new { key = "multiclass-skill", selected = new[] { "stealth" } },
            },
        });

        Assert.Equal([("fighter", 2), ("rogue", 1)], after.Classes.Select(c => (c.ClassIndex, c.Level)));
        Assert.Contains(after.Proficiencies, p => p is { Type: "Tool", Key: "thieves-tools" });
        Assert.True(after.Sheet.Skills.Single(k => k.Index == "athletics").Expertise);
        Assert.True(after.Sheet.Skills.Single(k => k.Index == "stealth").Proficient);
    }

    [Fact]
    public async Task Hit_points_out_of_the_die_range_are_rejected()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveAsync(s, "fighter", 1, FighterScores);

        Assert.Equal(HttpStatusCode.BadRequest, (await PostAsync(s.Player, hero.Id, new { classIndex = "fighter", hitPointsRolled = 11 })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await PostAsync(s.Player, hero.Id, new { classIndex = "fighter", hitPointsRolled = 0 })).StatusCode);
        Assert.Equal(2, (await s.Player.GetCharacterAsync(hero.Id)).PendingLevelUpTo);
    }

    [Fact]
    public async Task Players_need_a_granted_level_but_dms_level_up_directly()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveAsync(s, "fighter", 1, FighterScores, grant: false);

        Assert.Equal(HttpStatusCode.Conflict, (await s.Player.Client.GetAsync(Url(hero.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.Conflict, (await PostAsync(s.Player, hero.Id, new { hitPointsRolled = 5 })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Outsider.Client.GetAsync(Url(hero.Id))).StatusCode);

        var after = await ApplyAsync(s.Dm, hero.Id, new { hitPointsRolled = 5 });

        Assert.Equal(2, after.Classes.Single().Level);
    }

    [Fact]
    public async Task Defense_adds_1_to_the_armor_class_only_with_armor_and_shows_in_the_breakdown()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var paladin = await ActiveAsync(s, "paladin", 1, new { str = 16, dex = 10, con = 14, @int = 8, wis = 10, cha = 14 });

        var plan = await PlanAsync(s.Player, paladin.Id);
        var style = Assert.Single(plan.Choices, c => c.Key == "fighting-style");
        Assert.Equal(
            ["fighting-style-defense", "fighting-style-dueling", "fighting-style-great-weapon-fighting", "fighting-style-protection"],
            style.Options.Select(o => o.Index).Order());
        var preview = Assert.Single(style.Options.Single(o => o.Index == "fighting-style-defense").EffectsPreview);
        Assert.Equal(("armorClass", 1, "while wearing armor"), (preview.Field, preview.Value, preview.Condition));

        var after = await ApplyAsync(s.Player, paladin.Id, new
        {
            hitPointsRolled = 6,
            choices = new object[] { new { key = "fighting-style", selected = new[] { "paladin-fighting-style-defense" } } },
        });
        Assert.Equal(10, after.Sheet.ArmorClass);
        Assert.DoesNotContain(after.Sheet.Breakdowns["armorClass"].Parts, p => p.Source == "feature");

        var mail = await s.Dm.AddItemAsync(paladin.Id, new { templateId = await s.Player.SrdItemIdAsync("Chain Mail"), quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(paladin.Id, mail.Id, new { equipped = true })).StatusCode);
        var armored = await s.Player.GetCharacterAsync(paladin.Id);

        Assert.Equal(17, armored.Sheet.ArmorClass);
        Assert.Contains(armored.Sheet.Breakdowns["armorClass"].Parts, p => p is { Source: "feature", Label: "Defense (level 2)", Value: 1 });
        Assert.Equal("fighting-style-defense", Assert.Single(armored.Choices).Selected.Single().Index);
    }

    [Fact]
    public async Task Bard_3_expertise_doubles_the_chosen_skills()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var bard = await ActiveAsync(
            s, "bard", 2, new { str = 8, dex = 14, con = 12, @int = 10, wis = 10, cha = 16 }, skills: ["stealth", "perception", "persuasion"]);

        var plan = await PlanAsync(s.Player, bard.Id);

        var expertise = Assert.Single(plan.Choices, c => c.Key == "expertise");
        Assert.Equal(["perception", "persuasion", "stealth"], expertise.Options.Where(o => o.Requires is null).Select(o => o.Index).Order());

        Assert.All(expertise.Options.Where(o => o.Requires is not null), o => Assert.Equal(("bonus-proficiencies", o.Index), (o.Requires!.ChoiceKey, o.Requires.Index)));
        Assert.Contains(expertise.Options, o => o.Index == "arcana" && o.Requires is not null);
        var bonus = Assert.Single(plan.Choices, c => c.Key == "bonus-proficiencies");
        Assert.Equal(("lore", 3), (bonus.SubclassIndex, bonus.Required));
        Assert.DoesNotContain(bonus.Options, o => o.Index == "stealth");
        var spells = Assert.Single(plan.Choices, c => c.Key == "spells-known");

        var after = await ApplyAsync(s.Player, bard.Id, new
        {
            classIndex = "bard",
            hitPointsRolled = 5,
            choices = new object[]
            {
                new { key = "subclass", selected = new[] { "lore" } },
                new { key = "bonus-proficiencies", selected = new[] { "arcana", "history", "insight" } },
                new { key = "expertise", selected = new[] { "stealth", "arcana" } },
                new { key = "spells-known", selected = new[] { spells.Options[0].Index } },
            },
        });

        var stealth = after.Sheet.Skills.Single(k => k.Index == "stealth");
        Assert.True(stealth.Expertise);
        Assert.Equal(2 + 2 + 2, stealth.Value);
        Assert.Contains(after.Sheet.Breakdowns["skill.stealth"].Parts, p => p.Source == "expertise");
        Assert.False(after.Sheet.Skills.Single(k => k.Index == "persuasion").Expertise);
        Assert.True(after.Sheet.Skills.Single(k => k.Index == "arcana").Proficient);

        Assert.True(after.Sheet.Skills.Single(k => k.Index == "arcana").Expertise);
        Assert.Equal("lore", after.Classes.Single().SubclassIndex);
    }
}
