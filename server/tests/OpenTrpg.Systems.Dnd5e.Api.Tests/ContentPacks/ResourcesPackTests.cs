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
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks.ResourcesPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class ResourcesPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class ResourcesPackTests(ResourcesPackApiFactory factory) : IClassFixture<ResourcesPackApiFactory>
{
    [Fact]
    public async Task A_resource_adds_its_table_formula_and_bonuses_and_explains_each_part()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, "fighter", 3, FighterScores, I("senda"));

        var brio = Resource(hero, I("brio"));
        Assert.Equal(5, brio.Max);
        Assert.Equal(5, brio.Breakdown!.Total);
        Assert.Contains(brio.Breakdown.Parts, p => p.Label.StartsWith("Reserva", StringComparison.Ordinal) && p.Value == 1);
        Assert.Contains(brio.Breakdown.Parts, p => p.Value == 2 && p.Label.Contains("Constitution", StringComparison.Ordinal));
        Assert.Equal(("feature", I("brio"), (string?)null), (brio.SourceKind, brio.SourceIndex, brio.SourceDescription));
    }

    [Fact]
    public async Task Initiative_and_recharge_dice_bring_the_uses_back()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, "fighter", 3, FighterScores, I("senda"));
        var url = ItemTestHelpers.Dnd5eCharacterUrl(hero.Id);
        var surge = Resource(hero, I("impulso"));
        var breath = Resource(hero, I("resuello"));
        Assert.Equal("Initiative", surge.Recharge);
        Assert.Equal(("d6", 5), (breath.RechargeRoll!.Dice, breath.RechargeRoll.Min));
        Assert.Null(surge.RechargeRoll);

        await SpendAsync(s, url, surge.Id);
        await SpendAsync(s, url, breath.Id);

        var initiative = await s.Player.Client.PostAsync($"{url}/resources/initiative", null);
        Assert.True(initiative.StatusCode == HttpStatusCode.OK, await initiative.Content.ReadAsStringAsync());
        var after = (await initiative.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal(0, Resource(after, I("impulso")).Used);
        Assert.Equal(1, Resource(after, I("resuello")).Used);

        var low = await RechargeAsync(s, url, breath.Id, 3);
        Assert.False(low.Recharged);
        Assert.Equal(1, Resource(low.Character, I("resuello")).Used);
        var high = await RechargeAsync(s, url, breath.Id, 5);
        Assert.True(high.Recharged);
        Assert.Equal(0, Resource(high.Character, I("resuello")).Used);

        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync($"{url}/resources/{breath.Id}/recharge-roll", new { value = 7 })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync($"{url}/resources/{surge.Id}/recharge-roll", new { value = 6 })).StatusCode);

        await SpendAsync(s, url, surge.Id);
        var rested = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/rest", new { kind = "short", characterIds = new[] { hero.Id } });
        Assert.True(rested.StatusCode == HttpStatusCode.OK, await rested.Content.ReadAsStringAsync());
        Assert.Equal(0, Resource(await s.Player.GetCharacterAsync(hero.Id), I("impulso")).Used);
    }

    [Fact]
    public async Task A_race_trait_gives_a_resource_takes_a_skill_away_and_grants_an_immunity_of_the_required_pack()
    {
        var s = await ScenarioAsync();
        var draft = await s.Player.CreateCharacterAsync(s.CampaignId, "Pétreo");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(draft.Id)}/sheet", new
        {
            raceIndex = I("petreo"),
            classes = new[] { new { classIndex = "fighter", level = 5 } },
            baseAbilities = FighterScores,
            applyRacialBonuses = false,
            proficiencies = new object[]
            {
                new { type = "Skill", key = "athletics", expertise = false },
                new { type = "Skill", key = "perception", expertise = false },
            },
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var hero = await s.Player.GetCharacterAsync(draft.Id);

        var tenacity = Resource(hero, I("tenacidad"));
        Assert.Equal(3, tenacity.Max);
        Assert.Equal("Tenacidad (race)", tenacity.Source);
        Assert.Equal(("trait", I("tenacidad"), "Rasgo ficticio."), (tenacity.SourceKind, tenacity.SourceIndex, tenacity.SourceDescription));
        Assert.False(hero.Sheet.Skills.Single(k => k.Index == "athletics").Proficient);
        Assert.True(hero.Sheet.Skills.Single(k => k.Index == "perception").Proficient);
        Assert.Equal(("athletics", "Pétreo"), (Assert.Single(hero.Sheet.LostSkills).Type, hero.Sheet.LostSkills[0].Label));
        Assert.Equal(Numb, Assert.Single(hero.Sheet.ConditionImmunities).Type);
    }

    [Fact]
    public async Task A_feat_grants_spells_cast_with_its_own_ability_and_uses_per_long_rest()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, "fighter", 3, new { str = 15, dex = 12, con = 14, @int = 16, wis = 10, cha = 8 }, I("senda"));

        var leveled = await LevelUpAsync(s, hero.Id, new { feat = I("chispa") });

        var casting = leveled.Sheet.Spellcasting.Single(c => c.ClassIndex == I("chispa"));
        Assert.Equal(("Chispa arcana", "int", 8 + 2 + 3), (casting.Name, casting.Ability, casting.SaveDc));
        Assert.Contains(leveled.Spells, sp => sp.SpellIndex == "magic-missile" && sp.ClassIndex == I("chispa") && sp.AlwaysPrepared);
        Assert.Contains(leveled.Spells, sp => sp.SpellIndex == "light" && sp.ClassIndex == I("chispa"));
        var uses = Resource(leveled, $"{I("chispa")}.magic-missile");
        Assert.Equal((1, "LongRest"), (uses.Max, uses.Recharge));
        Assert.Equal(("spell", "magic-missile"), (uses.SourceKind, uses.SourceIndex));
    }

    [Fact]
    public async Task A_spell_granted_with_uses_per_long_rest_is_cast_with_its_use_and_not_with_a_slot()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, "fighter", 3, new { str = 15, dex = 12, con = 14, @int = 16, wis = 10, cha = 8 }, I("senda"));
        var leveled = await LevelUpAsync(s, hero.Id, new { feat = I("chispa") });
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/spells/magic-missile/cast";

        var cast = await s.Player.Client.PostAsJsonAsync(url, new { classIndex = I("chispa"), level = 1 });
        Assert.True(cast.StatusCode == HttpStatusCode.OK, await cast.Content.ReadAsStringAsync());
        var result = (await cast.Content.ReadFromJsonAsync<SpellCastResultDto>())!;
        Assert.Equal(("use", 1, 0), (result.Cost, result.SlotLevel, result.UsesLeft));
        Assert.Equal(1, Resource(result.Character, $"{I("chispa")}.magic-missile").Used);
        Assert.Equal(leveled.SpellSlots, result.Character.SpellSlots);

        var again = await s.Player.Client.PostAsJsonAsync(url, new { classIndex = I("chispa") });
        Assert.Equal(HttpStatusCode.BadRequest, again.StatusCode);
        Assert.Contains("No uses of Magic Missile left until the long rest.", await again.Content.ReadAsStringAsync(), StringComparison.Ordinal);
    }

    [Fact]
    public async Task A_repeatable_feat_is_offered_again_and_counts_twice()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, "fighter", 3, FighterScores, I("senda"));
        var initiative = hero.Sheet.Initiative;

        await LevelUpAsync(s, hero.Id, new { feat = I("versatil") });
        await LevelUpAsync(s, hero.Id, null);
        var plan = await GrantAndPlanAsync(s, hero.Id);
        var asi = plan.Choices.Single(c => c.Kind == "AsiOrFeat");
        Assert.Contains(asi.Options, o => o.Index == I("versatil") && o.Eligible);
        Assert.DoesNotContain(asi.Options, o => o.Index == I("sacrificio") && !o.Eligible);

        var response = await PostLevelUpAsync(s, hero.Id, plan, new { feat = I("versatil") });
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        var twice = (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal(initiative + 2, twice.Sheet.Initiative);
        Assert.Equal(2, twice.Sheet.Breakdowns["initiative"].Parts.Count(p => p.Label.StartsWith("Versátil", StringComparison.Ordinal)));
    }

    [Fact]
    public async Task A_level_up_feat_asks_which_saving_throw_is_lost()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, "fighter", 3, FighterScores, I("senda"));
        var plan = await GrantAndPlanAsync(s, hero.Id);
        var feat = plan.Choices.Single(c => c.Kind == "AsiOrFeat").Options.Single(o => o.Index == I("sacrificio"));
        Assert.Equal(1, feat.RemoveSavingThrows!.Choose);
        Assert.Equal(["str", "con"], feat.RemoveSavingThrows.From);

        var missing = await PostLevelUpAsync(s, hero.Id, plan, new { feat = I("sacrificio") });
        Assert.Equal(HttpStatusCode.BadRequest, missing.StatusCode);
        var wrong = await PostLevelUpAsync(s, hero.Id, plan, new { feat = I("sacrificio"), removedSavingThrows = new[] { "wis" } });
        Assert.Equal(HttpStatusCode.BadRequest, wrong.StatusCode);
        var applied = await PostLevelUpAsync(s, hero.Id, plan, new { feat = I("sacrificio"), removedSavingThrows = new[] { "str" } });
        Assert.True(applied.StatusCode == HttpStatusCode.OK, await applied.Content.ReadAsStringAsync());

        var leveled = (await applied.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.False(leveled.Sheet.SavingThrows["str"].Proficient);
        Assert.True(leveled.Sheet.SavingThrows["con"].Proficient);
        Assert.Equal("Sacrificio (level 4)", Assert.Single(leveled.Sheet.LostSavingThrows).Label);
    }
}
