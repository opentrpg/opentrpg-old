using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.OriginChoices;

public partial class OriginChoicesEndpointsTests
{
    [Fact]
    public async Task Origin_languages_accept_up_to_the_offered_number()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await DraftAsync(s, "elf", "high-elf", "wizard");
        await PatchSheetAsync(s.Player, hero.Id, new { backgroundIndex = "acolyte" });

        var plan = await OriginAsync(s.Player, hero.Id);
        Assert.Equal(1, Assert.Single(plan.Choices, c => c.Key == "race.subrace.languages.extra-language").Choose);
        var background = Assert.Single(plan.Choices, c => c.Key == "background.languages.base");
        Assert.Equal((2, 0), (background.Choose, background.Required));

        var tooMany = await SaveAsync(s.Player, hero.Id, new { key = "race.subrace.languages.extra-language", selected = new[] { "Dwarvish", "Giant" } });
        Assert.Equal(HttpStatusCode.BadRequest, tooMany.StatusCode);
        await SaveOkAsync(s.Player, hero.Id,
            new { key = "race.subrace.languages.extra-language", selected = new[] { "Dwarvish" } },
            new { key = "background.languages.base", selected = new[] { "Giant" } });

        var detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Language", Key: "Dwarvish" });
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Language", Key: "Giant", Source: "Background" });
    }

    [Fact]
    public async Task Only_the_dm_adds_languages_to_an_active_character_through_the_sheet()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        var patch = new { proficiencies = new[] { new { type = "Language", key = "Orc", expertise = false } } };

        var owner = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", patch);
        Assert.Equal(HttpStatusCode.Accepted, owner.StatusCode);
        Assert.DoesNotContain((await s.Player.GetCharacterAsync(hero.Id)).Proficiencies, p => p is { Type: "Language", Key: "Orc" });

        await PatchSheetAsync(s.Dm, hero.Id, patch);
        Assert.Contains((await s.Player.GetCharacterAsync(hero.Id)).Proficiencies, p => p is { Type: "Language", Key: "Orc" });
    }
}
