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
    [Fact]
    public async Task Races_include_ability_bonuses_traits_and_subraces()
    {
        var races = await GetAsync<List<RaceSummaryDto>>($"{Base}/races");
        Assert.Equal(9, races.Count);

        var dwarf = await GetAsync<RaceDetailDto>($"{Base}/races/dwarf");
        Assert.Equal(25, dwarf.Speed);
        Assert.Equal([new AbilityBonusDto("con", 2)], dwarf.AbilityBonuses);
        Assert.Contains(dwarf.Traits, t => t.Index == "darkvision" && t.Description.Count > 0);
        Assert.Contains("Dwarvish", dwarf.Languages);
        var hillDwarf = Assert.Single(dwarf.Subraces);
        Assert.Equal("hill-dwarf", hillDwarf.Index);
        Assert.Equal([new AbilityBonusDto("wis", 1)], hillDwarf.AbilityBonuses);
        Assert.Contains(hillDwarf.Traits, t => t.Index == "dwarven-toughness");
    }

    [Fact]
    public async Task Spells_filter_by_level_and_class()
    {
        var page = await GetAsync<PagedResult<SpellSummaryDto>>($"{Base}/spells?level=3&class=wizard&pageSize=200");

        Assert.NotEmpty(page.Items);
        Assert.Equal(page.Total, page.Items.Count);
        Assert.All(page.Items, s => Assert.Equal(3, s.Level));
        Assert.All(page.Items, s => Assert.Contains("wizard", s.ClassIndexes));
        Assert.Contains(page.Items, s => s.Index == "fireball");
        Assert.DoesNotContain(page.Items, s => s.Index == "spirit-guardians");
    }

    [Fact]
    public async Task Spells_are_paged_and_ordered_by_level_and_name()
    {
        var first = await GetAsync<PagedResult<SpellSummaryDto>>($"{Base}/spells?pageSize=20");
        var second = await GetAsync<PagedResult<SpellSummaryDto>>($"{Base}/spells?page=2&pageSize=20");

        Assert.Equal(319, first.Total);
        Assert.Equal((1, 20), (first.Page, first.PageSize));
        Assert.Equal(20, first.Items.Count);
        Assert.Empty(first.Items.Select(s => s.Index).Intersect(second.Items.Select(s => s.Index)));
        Assert.All(first.Items, s => Assert.Equal(0, s.Level));

        var withClass = await GetAsync<PagedResult<SpellSummaryDto>>($"{Base}/spells?class=cleric&page=2&pageSize=10");
        Assert.Equal(2, withClass.Page);
        Assert.Equal(10, withClass.Items.Count);
        Assert.True(withClass.Total > 20);
    }

    [Fact]
    public async Task Spells_filter_by_search_school_ritual_and_concentration()
    {
        var search = await GetAsync<PagedResult<SpellSummaryDto>>($"{Base}/spells?search=FIRE");
        Assert.Contains(search.Items, s => s.Name == "Fireball");
        Assert.All(search.Items, s => Assert.Contains("fire", s.Name, StringComparison.OrdinalIgnoreCase));

        var rituals = await GetAsync<PagedResult<SpellSummaryDto>>($"{Base}/spells?ritual=true&school=divination&pageSize=200");
        Assert.NotEmpty(rituals.Items);
        Assert.All(rituals.Items, s => Assert.True(s.Ritual && s.School == "Divination"));

        var concentration = await GetAsync<PagedResult<SpellSummaryDto>>($"{Base}/spells?concentration=true&level=1&pageSize=200");
        Assert.NotEmpty(concentration.Items);
        Assert.All(concentration.Items, s => Assert.True(s.Concentration && s.Level == 1));
    }

    [Fact]
    public async Task Spell_query_is_validated()
    {
        var client = await ClientAsync();

        var response = await client.GetAsync($"{Base}/spells?level=12&pageSize=0");

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = await response.ReadProblemAsync();
        Assert.True(problem.HasFieldError("level"));
        Assert.True(problem.HasFieldError("pageSize"));
    }

    [Fact]
    public async Task Spell_detail_exposes_damage_and_saving_throw()
    {
        var fireball = await GetAsync<SpellDetailDto>($"{Base}/spells/fireball");

        Assert.Equal(3, fireball.Level);
        Assert.Equal("Evocation", fireball.School);
        Assert.Equal(["V", "S", "M"], fireball.Components);
        Assert.NotNull(fireball.Material);
        Assert.Equal("dex", fireball.DcAbility);
        Assert.NotEmpty(fireball.HigherLevel);
        Assert.NotNull(fireball.Damage);
        Assert.Equal("8d6", fireball.Damage.Dice);
        Assert.Equal("Fire", fireball.Damage.Type);
        Assert.Equal("14d6", fireball.Damage.AtSlotLevel![9]);

        var acidSplash = await GetAsync<SpellDetailDto>($"{Base}/spells/acid-splash");
        Assert.Equal("1d6", acidSplash.Damage!.Dice);
        Assert.Equal("4d6", acidSplash.Damage.AtCharacterLevel![17]);
    }

    [Fact]
    public async Task Spell_detail_exposes_healing_per_slot_level()
    {
        var cureWounds = await GetAsync<SpellDetailDto>($"{Base}/spells/cure-wounds");
        var fireball = await GetAsync<SpellDetailDto>($"{Base}/spells/fireball");

        Assert.NotNull(cureWounds.HealAtSlotLevel);
        Assert.Equal("1d8 + MOD", cureWounds.HealAtSlotLevel[1]);
        Assert.Equal("9d8 + MOD", cureWounds.HealAtSlotLevel[9]);
        Assert.Null(fireball.HealAtSlotLevel);
    }
}
