using System.Net.Http.Json;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.OriginChoices;

public partial class OriginChoicesEndpointsTests
{
    [Fact]
    public async Task Origin_choice_names_follow_the_request_language()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await DraftAsync(s, "half-elf", null, "barbarian");
        await PatchSheetAsync(s.Player, hero.Id, new { backgroundIndex = "acolyte" });

        var english = await OriginAsync(s.Player, hero.Id);
        Assert.Equal("Ability score increase (race)", Assert.Single(english.Choices, c => c.Key == "race.abilityBonuses").Name);
        Assert.Equal("Skills (race)", Assert.Single(english.Choices, c => c.Key == "race.skills.skill-versatility").Name);
        Assert.Equal("Languages (background)", Assert.Single(english.Choices, c => c.Key == "background.languages.base").Name);

        using var request = new HttpRequestMessage(HttpMethod.Get, Url(hero.Id));
        request.Headers.AcceptLanguage.ParseAdd("es");
        var spanish = (await (await s.Player.Client.SendAsync(request)).Content.ReadFromJsonAsync<OriginChoicesDto>())!;
        Assert.Equal("Habilidades (raza)", Assert.Single(spanish.Choices, c => c.Key == "race.skills.skill-versatility").Name);
        Assert.Equal("Idiomas (trasfondo)", Assert.Single(spanish.Choices, c => c.Key == "background.languages.base").Name);
    }
}
