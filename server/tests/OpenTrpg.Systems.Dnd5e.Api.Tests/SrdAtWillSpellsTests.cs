using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public sealed class SrdAtWillSpellsTests(SrdOnlyApiFactory factory) : IClassFixture<SrdOnlyApiFactory>
{
    [Fact]
    public async Task An_at_will_invocation_spell_is_cast_without_a_slot_even_with_none_left()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var warlock = await CreateAsync(s, "warlock", "fiend");
        await LevelUpAsync(s, warlock.Id, ["eldritch-invocation-beast-speech", "eldritch-invocation-armor-of-shadows"]);
        var spent = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(warlock.Id)}/spell-slots/0/spend", new { amount = 2 });
        Assert.Equal(HttpStatusCode.OK, spent.StatusCode);

        var first = await CastAsync(s, warlock.Id, "speak-with-animals");
        var second = await CastAsync(s, warlock.Id, "speak-with-animals");

        Assert.Equal(HttpStatusCode.OK, first.StatusCode);
        var result = (await second.Content.ReadFromJsonAsync<SpellCastResultDto>())!;
        Assert.Equal((SpellCastCosts.AtWill, (int?)null), (result.Cost, result.SlotLevel));
        Assert.Equal(2, result.Character.SpellSlots.Single(slot => slot.Level == 0).Used);
        var sheet = await s.Player.GetCharacterAsync(warlock.Id);
        Assert.True(sheet.Spells.Single(sp => sp.SpellIndex == "speak-with-animals").AtWill);
        Assert.True(sheet.Spells.Single(sp => sp.SpellIndex == "mage-armor").AtWill);
    }

    [Fact]
    public async Task A_granted_spell_without_the_flag_still_needs_a_slot()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await CreateAsync(s, "cleric", "life");
        var spent = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(cleric.Id)}/spell-slots/1/spend", new { amount = 2 });
        Assert.Equal(HttpStatusCode.OK, spent.StatusCode);

        var cast = await CastAsync(s, cleric.Id, "bless");

        Assert.Equal(HttpStatusCode.BadRequest, cast.StatusCode);
        Assert.False((await s.Player.GetCharacterAsync(cleric.Id)).Spells.Single(sp => sp.SpellIndex == "bless").AtWill);
    }

    private static Task<HttpResponseMessage> CastAsync(CampaignScenario s, Guid id, string spell) =>
        s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/spells/{spell}/cast", new { });

    private static async Task<CharacterDetailDto> CreateAsync(CampaignScenario s, string classIndex, string subclass)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Lanzador");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            raceIndex = "human",
            classes = new[] { new { classIndex, subclassIndex = subclass, level = 1 } },
            baseAbilities = new { str = 10, dex = 12, con = 12, @int = 10, wis = 14, cha = 16 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        return hero;
    }

    private static async Task LevelUpAsync(CampaignScenario s, Guid id, string[] invocations)
    {
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { id } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up";
        var plan = (await s.Player.Client.GetFromJsonAsync<LevelUpPlanDto>(url))!;
        var answers = plan.Choices.Where(c => c.Required > 0).Select(c => new
        {
            key = c.Key,
            selected = c.SetId == "eldritch-invocations" ? invocations : c.Options.Where(o => o.Eligible).Take(c.Required).Select(o => o.Index).ToArray(),
        });
        var applied = await s.Player.Client.PostAsJsonAsync(url, new { hitPointsRolled = 5, choices = answers });
        Assert.True(applied.StatusCode == HttpStatusCode.OK, await applied.Content.ReadAsStringAsync());
    }
}
