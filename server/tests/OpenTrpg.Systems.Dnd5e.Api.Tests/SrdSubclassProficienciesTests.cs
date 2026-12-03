using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public sealed class SrdSubclassProficienciesTests(SrdOnlyApiFactory factory) : IClassFixture<SrdOnlyApiFactory>
{
    [Fact]
    public async Task Srd_life_domain_grants_heavy_armor_from_its_first_level()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var cleric = await s.Player.Client.GetFromJsonAsync<ClassDetailDto>("/api/v1/systems/dnd5e/catalog/classes/cleric");
        var life = cleric!.Subclasses.Single(c => c.Index == "life").Levels.Single(l => l.Level == 1);
        Assert.Equal(["heavy-armor"], life.Grants!.Armor);

        Assert.Contains("heavy-armor", await ArmorAsync(s, "life"));
        Assert.DoesNotContain("heavy-armor", await ArmorAsync(s, null));
    }

    private static async Task<List<string>> ArmorAsync(CampaignScenario s, string? subclassIndex)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Clériga");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            raceIndex = "human",
            classes = new[] { new { classIndex = "cleric", subclassIndex, level = 1 } },
            baseAbilities = new { str = 10, dex = 10, con = 12, @int = 10, wis = 16, cha = 10 },
            applyRacialBonuses = false,
        });

        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var detail = (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        return detail.Proficiencies.Where(p => p.Type == "Armor").Select(p => p.Key).ToList();
    }
}
