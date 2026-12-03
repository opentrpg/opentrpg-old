using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public sealed class SrdHeavyArmorSpeedTests(SrdOnlyApiFactory factory) : IClassFixture<SrdOnlyApiFactory>
{
    [Theory]
    [InlineData("dwarf", 25, false)]
    [InlineData("human", 20, true)]
    public async Task Srd_dwarf_speed_is_not_reduced_by_heavy_armor_it_lacks_the_strength_for(string race, int speed, bool penalty)
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Acorazado");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            raceIndex = race,
            classes = new[] { new { classIndex = "fighter", subclassIndex = (string?)null, level = 1 } },
            baseAbilities = new { str = 8, dex = 10, con = 14, @int = 10, wis = 12, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());

        var chainMail = await s.Dm.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync("Chain Mail"), quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, chainMail.Id, new { equipped = true })).StatusCode);

        var sheet = (await s.Player.GetCharacterAsync(hero.Id)).Sheet;
        Assert.Equal(speed, sheet.Speed);
        Assert.Equal(penalty, sheet.Breakdowns["speed"].Parts.Any(p => p.Source == BreakdownSources.Armor));
    }
}
