using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public partial class CatalogEndpointsTests
{
    [Theory]
    [InlineData("/attribution")]
    [InlineData("/classes")]
    [InlineData("/spells")]
    [InlineData("/items")]
    [InlineData("/conditions")]
    public async Task Catalog_requires_authentication(string path)
    {
        var response = await factory.CreateClient().GetAsync(Base + path);

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Attribution_contains_the_cc_by_notice()
    {
        var attribution = await GetAsync<AttributionDto>($"{Base}/attribution");

        Assert.Equal("srd-5.1", attribution.Ruleset);
        Assert.Equal("CC-BY-4.0", attribution.License);
        Assert.Contains("Creative Commons", attribution.Text);
        Assert.Contains("System Reference Document 5.1", attribution.Text);
    }

    [Fact]
    public async Task Classes_are_listed_by_name_with_spellcasting_progression()
    {
        var classes = await GetAsync<List<ClassSummaryDto>>($"{Base}/classes");

        Assert.Equal(12, classes.Count);
        Assert.Equal(classes.Select(c => c.Name).Order(StringComparer.Ordinal), classes.Select(c => c.Name));

        var byIndex = classes.ToDictionary(c => c.Index);
        Assert.Equal((1, false, "int"), (byIndex["wizard"].SpellcastingLevel, byIndex["wizard"].IsPactCaster, byIndex["wizard"].SpellcastingAbility));
        Assert.Equal((1, true), (byIndex["warlock"].SpellcastingLevel, byIndex["warlock"].IsPactCaster));
        Assert.Equal(2, byIndex["paladin"].SpellcastingLevel);
        Assert.Equal(2, byIndex["ranger"].SpellcastingLevel);
        Assert.Equal((0, false, (string?)null), (byIndex["fighter"].SpellcastingLevel, byIndex["fighter"].IsSpellcaster, byIndex["fighter"].SpellcastingAbility));
        Assert.Equal("Primal Path", byIndex["barbarian"].SubclassFlavor);
        Assert.Equal(["str", "con"], byIndex["barbarian"].SavingThrows);
    }

    [Fact]
    public async Task Wizard_detail_has_20_levels_with_first_level_slots()
    {
        var wizard = await GetAsync<ClassDetailDto>($"{Base}/classes/wizard");

        Assert.Equal(6, wizard.HitDie);
        Assert.Equal(20, wizard.Levels.Count);
        Assert.Equal(Enumerable.Range(1, 20), wizard.Levels.Select(l => l.Level));
        var first = wizard.Levels[0];
        Assert.Equal([2, 0, 0, 0, 0, 0, 0, 0, 0], first.SpellSlots);
        Assert.Equal(3, first.CantripsKnown);
        Assert.Equal(2, first.ProfBonus);
        Assert.Contains(first.Features, f => f.Index == "arcane-recovery" && f.Description.Count > 0);
        Assert.Equal([4, 3, 3, 3, 3, 2, 2, 1, 1], wizard.Levels[19].SpellSlots);
        Assert.DoesNotContain(wizard.ProficiencyNames, p => p.StartsWith("Saving Throw", StringComparison.Ordinal));
        Assert.Contains("Spellbook", wizard.StartingEquipmentText);

        var evocation = Assert.Single(wizard.Subclasses);
        Assert.Equal("evocation", evocation.Index);
        Assert.Contains(evocation.Levels, l => l.Level == 2 && l.Features.Any(f => f.Index == "sculpt-spells"));
    }

    [Theory]
    [InlineData("rogue", 4, 11)]
    [InlineData("wizard", 2, 6)]
    [InlineData("bard", 3, 18)]
    [InlineData("monk", 2, 6)]
    public async Task Class_detail_exposes_the_level_one_skill_choice(string index, int choose, int count)
    {
        var detail = await GetAsync<ClassDetailDto>($"{Base}/classes/{index}");

        Assert.Equal(choose, detail.SkillChoices.Choose);
        Assert.Equal(count, detail.SkillChoices.From.Count);
        Assert.All(detail.SkillChoices.From, s => Assert.DoesNotContain("skill-", s));
    }

    [Fact]
    public async Task Rogue_skill_choice_lists_its_skills_and_ignores_tool_choices()
    {
        var rogue = await GetAsync<ClassDetailDto>($"{Base}/classes/rogue");
        var wizard = await GetAsync<ClassDetailDto>($"{Base}/classes/wizard");

        Assert.Contains("acrobatics", rogue.SkillChoices.From);
        Assert.Contains("sleight-of-hand", rogue.SkillChoices.From);
        Assert.DoesNotContain("arcana", rogue.SkillChoices.From);
        Assert.Equal(["arcana", "history", "insight", "investigation", "medicine", "religion"], wizard.SkillChoices.From);
    }

    [Fact]
    public async Task Fixed_tool_proficiencies_of_a_class_are_catalog_item_indexes()
    {
        var rogue = await GetAsync<ClassDetailDto>($"{Base}/classes/rogue");
        var druid = await GetAsync<ClassDetailDto>($"{Base}/classes/druid");
        var wizard = await GetAsync<ClassDetailDto>($"{Base}/classes/wizard");

        Assert.Contains("Thieves' Tools", rogue.ProficiencyNames);
        Assert.Equal(["thieves-tools"], rogue.ToolProficiencies);
        Assert.Equal(["herbalism-kit"], druid.ToolProficiencies);
        Assert.Empty(wizard.ToolProficiencies);
    }

    [Fact]
    public async Task Class_specific_counters_are_exposed_as_an_object()
    {
        var barbarian = await GetAsync<ClassDetailDto>($"{Base}/classes/barbarian");

        Assert.Equal(3, barbarian.Levels[2].ClassSpecific.GetProperty("rage_count").GetInt32());
        Assert.All(barbarian.Levels, l => Assert.Equal(9, l.SpellSlots.Count));
        Assert.All(barbarian.Levels, l => Assert.All(l.SpellSlots, s => Assert.Equal(0, s)));
    }

    [Fact]
    public async Task Unknown_catalog_entries_return_404()
    {
        var client = await ClientAsync();

        Assert.Equal(HttpStatusCode.NotFound, (await client.GetAsync($"{Base}/classes/artificer")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await client.GetAsync($"{Base}/races/kender")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await client.GetAsync($"{Base}/spells/nope")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await client.GetAsync($"{Base}/items/{Guid.NewGuid()}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await client.GetAsync($"{Base}/features/nope")).StatusCode);
    }
}
