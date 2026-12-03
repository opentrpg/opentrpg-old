using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public sealed class SrdExtraAttackTests(SrdOnlyApiFactory factory) : IClassFixture<SrdOnlyApiFactory>
{
    [Theory]
    [InlineData("fighter", 4, 1, null)]
    [InlineData("fighter", 5, 2, "Extra Attack (level 5)")]
    [InlineData("fighter", 11, 3, "Extra Attack (level 5)")]
    [InlineData("fighter", 20, 4, "Extra Attack (level 5)")]
    [InlineData("paladin", 5, 2, "Extra Attack (level 5)")]
    [InlineData("barbarian", 5, 2, "Extra Attack (level 5)")]
    public async Task Srd_extra_attack_sets_the_attacks_per_action(string classIndex, int level, int attacks, string? source)
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Atacante");

        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex, subclassIndex = (string?)null, level } },
            baseAbilities = new { str = 16, dex = 12, con = 14, @int = 8, wis = 10, cha = 12 },
            applyRacialBonuses = false,
        });

        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var sheet = (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!.Sheet;
        Assert.Equal((attacks, source), (sheet.AttacksPerAction, sheet.AttacksPerActionSource));
    }
}
