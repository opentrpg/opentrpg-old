using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public sealed class SrdAuraOfProtectionTests(SrdOnlyApiFactory factory) : IClassFixture<SrdOnlyApiFactory>
{
    [Theory]
    [InlineData(14, 2)]
    [InlineData(8, 1)]
    public async Task Srd_aura_of_protection_adds_the_charisma_modifier_with_a_minimum_of_one_to_every_save(int charisma, int bonus)
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var before = await SavesAsync(s, 5, charisma);
        var after = await SavesAsync(s, 6, charisma);

        Assert.All(before.Keys, ability => Assert.Equal(before[ability].Value + bonus, after[ability].Value));
    }

    [Theory]
    [InlineData(14, "2")]
    [InlineData(8, "1")]
    public async Task Srd_aura_of_protection_panel_row_shows_the_save_bonus(int charisma, string bonus)
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var paladin = await PaladinAsync(s, 6, charisma);

        var row = Assert.Single(paladin.Combat.Panels).Rows.Single(r => r.Id == "aura-of-protection");
        Assert.Equal(bonus, row.Values!["bonus"]);
    }

    private static async Task<IReadOnlyDictionary<string, SavingThrowDto>> SavesAsync(CampaignScenario s, int level, int charisma)
    {
        var saves = (await PaladinAsync(s, level, charisma)).Sheet.SavingThrows;
        Assert.Equal(6, saves.Count);
        return saves;
    }

    private static async Task<CharacterDetailDto> PaladinAsync(CampaignScenario s, int level, int charisma)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Paladín");
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "paladin", subclassIndex = "devotion", level } },
            baseAbilities = new { str = 16, dex = 10, con = 14, @int = 8, wis = 12, cha = charisma },
            applyRacialBonuses = false,
        });

        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
