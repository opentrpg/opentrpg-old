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
    public async Task Warlock_2_asks_for_two_invocations_filtered_by_their_prerequisites()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var scores = new { str = 8, dex = 14, con = 14, @int = 10, wis = 10, cha = 16 };
        var warlock = await ActiveAsync(s, "warlock", 1, scores, subclass: "fiend");

        var plan = await PlanAsync(s.Player, warlock.Id);

        var invocations = Assert.Single(plan.Choices, c => c.Key == "eldritch-invocations");
        Assert.Equal(("OptionSet", 2, 2, "everyLevel"), (invocations.Kind, invocations.Choose, invocations.Required, invocations.Replace?.Policy));
        var agonizing = Assert.Single(invocations.Options, o => o.Index == "eldritch-invocation-agonizing-blast");
        Assert.False(agonizing.Eligible);
        Assert.Contains("Eldritch Blast", agonizing.Reason);
        Assert.False(Assert.Single(invocations.Options, o => o.Index == "eldritch-invocation-thirsting-blade").Eligible);
        Assert.True(Assert.Single(invocations.Options, o => o.Index == "eldritch-invocation-armor-of-shadows").Eligible);
        var spells = Assert.Single(plan.Choices, c => c.Key == "spells-known");
        Assert.All(spells.Options, o => Assert.Equal(1, o.SpellLevel));

        await PatchSheetAsync(s.Dm, warlock.Id, new { spells = new[] { new { spellIndex = "eldritch-blast", classIndex = "warlock", isPrepared = true } } });
        var withCantrip = await PlanAsync(s.Player, warlock.Id);
        Assert.True(withCantrip.Choices.Single(c => c.Key == "eldritch-invocations").Options.Single(o => o.Index == "eldritch-invocation-agonizing-blast").Eligible);

        var rejected = await PostAsync(s.Player, warlock.Id, new
        {
            classIndex = "warlock",
            hitPointsRolled = 4,
            choices = new object[]
            {
                new { key = "eldritch-invocations", selected = new[] { "eldritch-invocation-agonizing-blast", "eldritch-invocation-thirsting-blade" } },
                new { key = "spells-known", selected = new[] { spells.Options[0].Index } },
            },
        });
        Assert.Equal(HttpStatusCode.BadRequest, rejected.StatusCode);

        var after = await ApplyAsync(s.Player, warlock.Id, new
        {
            classIndex = "warlock",
            hitPointsRolled = 4,
            choices = new object[]
            {
                new { key = "eldritch-invocations", selected = new[] { "eldritch-invocation-agonizing-blast", "eldritch-invocation-armor-of-shadows" } },
                new { key = "spells-known", selected = new[] { spells.Options[0].Index } },
            },
        });

        Assert.Contains(after.Spells, sp => sp is { SpellIndex: "mage-armor", AlwaysPrepared: true });
        Assert.Contains(after.Spells, sp => sp.SpellIndex == spells.Options[0].Index && sp.IsPrepared && !sp.AlwaysPrepared);
        Assert.Equal(
            ["Agonizing Blast", "Armor of Shadows"],
            after.Choices.Single(c => c.Key == "eldritch-invocations").Selected.Select(x => x.Name).Order());
        var items = Assert.Single(after.Combat.Panels).Rows.Single(r => r.Id == "eldritch-invocations").Items!;
        Assert.Equal(2, items.Count);
        Assert.All(items, i => Assert.NotEmpty(i.Description!));
    }

    [Fact]
    public async Task Warlock_3_may_replace_an_invocation_and_loses_the_spell_it_granted()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var warlock = await ActiveAsync(s, "warlock", 1, new { str = 8, dex = 14, con = 14, @int = 10, wis = 10, cha = 16 }, subclass: "fiend");
        var level2 = await PlanAsync(s.Player, warlock.Id);
        var spell2 = level2.Choices.Single(c => c.Key == "spells-known").Options[0].Index;
        await ApplyAsync(s.Player, warlock.Id, new
        {
            hitPointsRolled = 4,
            choices = new object[]
            {
                new { key = "eldritch-invocations", selected = new[] { "eldritch-invocation-armor-of-shadows", "eldritch-invocation-devils-sight" } },
                new { key = "spells-known", selected = new[] { spell2 } },
            },
        });
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { warlock.Id } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);

        var plan = await PlanAsync(s.Player, warlock.Id);

        var invocations = Assert.Single(plan.Choices, c => c.Key == "eldritch-invocations");
        Assert.Equal((0, 0, "everyLevel"), (invocations.Choose, invocations.Required, invocations.Replace?.Policy));
        Assert.Equal(["eldritch-invocation-armor-of-shadows", "eldritch-invocation-devils-sight"], invocations.Known.Select(k => k.Index).Order());
        Assert.DoesNotContain(invocations.Options, o => o.Index == "eldritch-invocation-armor-of-shadows");
        var boon = Assert.Single(plan.Choices, c => c.Key == "pact-boon");
        var spell3 = plan.Choices.Single(c => c.Key == "spells-known").Options.First(o => o.Index != spell2).Index;

        var after = await ApplyAsync(s.Player, warlock.Id, new
        {
            hitPointsRolled = 4,
            choices = new object[]
            {
                new { key = "pact-boon", selected = new[] { "pact-of-the-chain" } },
                new { key = "spells-known", selected = new[] { spell3 } },
                new { key = "eldritch-invocations", selected = new[] { "eldritch-invocation-beast-speech" }, replaced = new[] { "eldritch-invocation-armor-of-shadows" } },
            },
        });

        Assert.DoesNotContain(after.Spells, sp => sp.SpellIndex == "mage-armor");
        Assert.Contains(after.Spells, sp => sp is { SpellIndex: "speak-with-animals", AlwaysPrepared: true });
        Assert.Contains(after.Spells, sp => sp is { SpellIndex: "find-familiar", AlwaysPrepared: true });
        var replacement = after.Choices.Single(c => c.Key == "eldritch-invocations" && c.Level == 3);
        Assert.Equal(("Beast Speech", "Armor of Shadows"), (replacement.Selected.Single().Name, replacement.Replaced.Single().Name));
        Assert.Contains(boon.Options, o => o.Index == "pact-of-the-tome");
    }

    [Fact]
    public async Task Wizard_2_adds_two_spellbook_spells_of_a_castable_level_known_but_not_prepared()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var wizard = await ActiveAsync(s, "wizard", 1, new { str = 8, dex = 14, con = 12, @int = 16, wis = 10, cha = 10 });

        var plan = await PlanAsync(s.Player, wizard.Id);

        var spellbook = Assert.Single(plan.Choices, c => c.Key == "spellbook");
        Assert.Equal(("SpellbookSpells", 2), (spellbook.Kind, spellbook.Required));
        Assert.NotEmpty(spellbook.Options);
        Assert.All(spellbook.Options, o => Assert.Equal(1, o.SpellLevel));
        Assert.Contains(spellbook.Options, o => o.Index == "magic-missile");
        Assert.DoesNotContain(spellbook.Options, o => o.Index == "cure-wounds");
        Assert.Equal((1, 3), (plan.Spellcasting!.MaxSpellLevel, plan.Spellcasting.SpellSlots[0]));
        Assert.Contains(plan.Choices, c => c.Kind == "Subclass");

        var after = await ApplyAsync(s.Player, wizard.Id, new
        {
            classIndex = "wizard",
            hitPointsRolled = 3,
            choices = new object[]
            {
                new { key = "subclass", selected = new[] { "evocation" } },
                new { key = "spellbook", selected = new[] { "magic-missile", "shield" } },
            },
        });

        Assert.Equal(["magic-missile", "shield"], after.Spells.Where(sp => sp.ClassIndex == "wizard").Select(sp => sp.SpellIndex).Order());
        Assert.All(after.Spells, sp => Assert.False(sp.IsPrepared));
        Assert.Equal("evocation", after.Classes.Single().SubclassIndex);
    }
}
