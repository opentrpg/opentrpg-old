using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class ContentPackFullApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class ContentPackFullTests(ContentPackFullApiFactory factory) : IClassFixture<ContentPackFullApiFactory>
{
    [Fact]
    public async Task A_full_pack_imports_every_section_and_the_compendium_serves_them()
    {
        var admin = await factory.CreateAdminClientAsync();
        var result = await ImportExampleAsync(admin);
        if (result is not null)
        {
            Assert.Equal((PackId, 1, "dnd5e"), (result.Id, result.FormatVersion, result.SystemId));
            Assert.Empty(result.Requires);
            Assert.Equal(
                (1, 1, 1, 1, 1, 2, 2, 2, 1, 1),
                (result.Counts["classes"], result.Counts["subclasses"], result.Counts["feats"], result.Counts["creatures"], result.Counts["rules"],
                    result.Counts["reference"], result.Counts["items"], result.Counts["spells"], result.Counts["races"], result.Counts["conditions"]));
        }

        var weaver = await GetAsync<ClassDetailDto>(admin, $"{CatalogUrl}/classes/{Weaver}");
        Assert.Equal((PackId, 8, 2, "Coro"), (weaver.Source, weaver.HitDie, weaver.SubclassLevel, weaver.SubclassFlavor));
        Assert.Equal(Enumerable.Range(1, 20), weaver.Levels.Select(l => l.Level));
        Assert.Equal(("table", "prepared", true), (weaver.Spellcasting!.Progression, weaver.Spellcasting.Preparation, weaver.Spellcasting.Ritual));
        Assert.True(weaver.IsSpellcaster);
        Assert.Equal([2, 0, 0, 0, 0, 0, 0, 0, 0], weaver.Levels[0].SpellSlots);
        Assert.Equal([4, 2, 0, 0, 0, 0, 0, 0, 0], weaver.Levels[3].SpellSlots);
        Assert.Equal([4, 3, 2, 0, 0, 0, 0, 0, 0], weaver.Levels[4].SpellSlots);
        Assert.Equal([4, 3, 3, 3, 3, 2, 1, 1, 1], weaver.Levels[19].SpellSlots);
        Assert.Equal((2, 3, 4), (weaver.Levels[0].CantripsKnown, weaver.Levels[3].CantripsKnown, weaver.Levels[9].CantripsKnown));
        Assert.Equal((2, 3, 6), (weaver.Levels[0].ProfBonus, weaver.Levels[4].ProfBonus, weaver.Levels[19].ProfBonus));
        Assert.Equal((0, 1, 5), (weaver.Levels[2].AbilityScoreBonuses, weaver.Levels[3].AbilityScoreBonuses, weaver.Levels[19].AbilityScoreBonuses));
        Assert.Contains(weaver.Levels[0].Features, f => f.Index == "ecos-ejemplo-eco-resonante");
        var resource = Assert.Single(weaver.Resources);
        Assert.Equal((Echoes, "ShortRest", 2, 3, 5), (resource.Key, resource.Recharge, resource.MaxByLevel![1], resource.MaxByLevel[5], resource.MaxByLevel[20]));
        Assert.Equal(13, weaver.Multiclassing!.Prerequisites["int"]);
        var subclass = Assert.Single(weaver.Subclasses, x => x.Source == PackId);
        Assert.Equal((Choir, PackId), (subclass.Index, subclass.Source));
        Assert.Contains((await GetAsync<List<ClassSummaryDto>>(admin, $"{CatalogUrl}/classes")), c => c.Index == Weaver && c.Source == PackId);

        var firstLevel = await GetAsync<PagedResult<SpellSummaryDto>>(admin, $"{CatalogUrl}/spells?class={Weaver}&level=1&pageSize=200");
        Assert.Contains(firstLevel.Items, s => s.Index == "ecos-ejemplo-onda");
        Assert.Contains(firstLevel.Items, s => s.Index == "magic-missile");
        Assert.DoesNotContain(firstLevel.Items, s => s.Index == "cure-wounds");

        var gun = Assert.Single((await GetAsync<PagedResult<ItemSummaryDto>>(admin, $"{CatalogUrl}/items?search=trueno%20de%20mano")).Items);
        var gunDetail = await GetAsync<ItemDetailDto>(admin, $"{CatalogUrl}/items/{gun.Id}");
        Assert.Equal(("1d10", "piercing", 30, 90), (gunDetail.DamageDice, gunDetail.DamageType, gunDetail.RangeNormal, gunDetail.RangeLong));
        Assert.Contains("firearm", gunDetail.Properties);
        Assert.Equal(2, gunDetail.SystemData!.Value.GetProperty("firearm").GetProperty("misfire").GetInt32());
        var bullet = Assert.Single((await GetAsync<PagedResult<ItemSummaryDto>>(admin, $"{CatalogUrl}/items?search=bala%20de%20eco")).Items);
        Assert.True((await GetAsync<ItemDetailDto>(admin, $"{CatalogUrl}/items/{bullet.Id}")).SystemData!.Value.GetProperty("ammunition").GetBoolean());

        var bat = Assert.Single((await GetAsync<List<CreatureSummaryDto>>(admin, $"{CatalogUrl}/creatures?search=eco")), b => b.Index == "ecos-ejemplo-murcielago-eco");
        Assert.Equal((PackId, "beast"), (bat.Source, bat.Type));
        var batDetail = await GetAsync<CreatureDto>(admin, $"{CatalogUrl}/creatures/ecos-ejemplo-murcielago-eco");
        Assert.Equal((12, 3, PackId), (batDetail.ArmorClass, batDetail.HitPoints, batDetail.Source));
        Assert.Contains(await GetAsync<List<ConditionDto>>(admin, $"{CatalogUrl}/conditions"), c => c.Index == "ecos-ejemplo-resonando" && c.Source == PackId);
        Assert.Contains(await GetAsync<List<RuleSummaryDto>>(admin, $"{CatalogUrl}/rules"), r => r.Index == "ecos-ejemplo-resonancia" && r.Category == "variant");
        Assert.Single(await GetAsync<List<RuleSummaryDto>>(admin, $"{CatalogUrl}/rules?category=Variant&q=ecos"));
        Assert.Empty(await GetAsync<List<RuleSummaryDto>>(admin, $"{CatalogUrl}/rules?category=equipment"));
        var rule = await GetAsync<RuleDto>(admin, $"{CatalogUrl}/rules/ecos-ejemplo-resonancia");
        Assert.Equal(PackId, rule.Source);
        Assert.Equal(["ecos"], rule.Tags);
        Assert.Single(rule.Body);
        var languages = await GetAsync<List<ReferenceEntryDto>>(admin, $"{CatalogUrl}/reference/languages");
        Assert.Contains(languages, l => l.Index == "common" && l.Source == "srd");
        Assert.Contains(languages, l => l.Index == "ecos-ejemplo-lengua-del-eco" && l.Source == PackId);
        Assert.Contains(await GetAsync<List<ReferenceEntryDto>>(admin, $"{CatalogUrl}/reference/damageTypes"), d => d.Index == "ecos-ejemplo-sonico");
        Assert.Equal(HttpStatusCode.NotFound, (await admin.GetAsync($"{CatalogUrl}/reference/monsters")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await admin.GetAsync($"{CatalogUrl}/rules/no-such-rule")).StatusCode);
    }

    [Fact]
    public async Task A_character_of_the_new_class_is_created_and_levelled_to_5_through_the_api()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportExampleAsync(admin);
        var s = await ScenarioWithPackAsync();
        var hero = await DraftAsync(s, Weaver, level: 1, intelligence: 15, race: "ecos-ejemplo-resonante");
        Assert.Equal(("Tejedor de ecos", "Resonante"), (hero.Classes.Single().ClassName, hero.RaceName));
        Assert.Equal(17, hero.Sheet.Abilities["int"].Score);
        Assert.Equal(2, hero.SpellSlots.Single(sl => sl.Level == 1).Max);
        Assert.Equal(2, hero.Resources.Single(r => r.Key == Echoes).Max);

        string? subclass = null;
        for (var level = 2; level <= 5; level++)
        {
            await GrantAsync(s, hero.Id);
            var plan = await PlanAsync(s.Player, hero.Id);
            Assert.Equal((Weaver, level, 8), (plan.ClassIndex, plan.ClassLevel, plan.HitDie));
            switch (level)
            {
                case 2:
                    var choir = Assert.Single(plan.Choices, c => c.Kind == "Subclass");
                    Assert.Equal(("Coro", 1), (choir.Name, choir.Required));
                    Assert.Equal([Choir], choir.Options.Select(o => o.Index));
                    break;
                case 4:
                    var asi = Assert.Single(plan.Choices, c => c.Kind == "AsiOrFeat");
                    Assert.Contains(asi.Options, o => o.Index == Feat);
                    var cantrips = Assert.Single(plan.Choices, c => c.Kind == "CantripsKnown");
                    Assert.Equal(1, cantrips.Required);
                    Assert.Contains(cantrips.Options, o => o.Index == "ecos-ejemplo-susurro");
                    Assert.Contains(cantrips.Options, o => o.Index == "fire-bolt");
                    Assert.All(cantrips.Options, o => Assert.Equal(0, o.SpellLevel));
                    break;
                default:
                    Assert.DoesNotContain(plan.Choices, c => c.Kind is "Subclass" or "AsiOrFeat");
                    break;
            }

            hero = await ApplyAsync(s.Player, hero.Id, new { classIndex = Weaver, hitPointsRolled = 5, choices = Answers(plan, hero) });
            subclass ??= hero.Classes.Single().SubclassIndex;
            Assert.Equal(level, hero.Classes.Single().Level);
        }

        var weaver = hero.Classes.Single();
        Assert.Equal((Choir, "Coro del Alba", 5, false), (weaver.SubclassIndex, weaver.SubclassName, weaver.Level, weaver.CatalogMissing));
        Assert.Equal([(1, 4), (2, 3), (3, 2)], hero.SpellSlots.Where(sl => sl.Max > 0).OrderBy(sl => sl.Level).Select(sl => (sl.Level, sl.Max)));
        Assert.Equal(3, hero.Resources.Single(r => r.Key == Echoes).Max);
        Assert.False(hero.CatalogMissing);
    }
}
