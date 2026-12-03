using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public class OriginInsteadNamesTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    private const string Instead = "background.skills.base.instead";

    [Fact]
    public async Task A_replacement_for_a_held_srd_skill_names_it_in_the_request_language()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            backgroundIndex = "acolyte",
            classes = new[] { new { classIndex = "fighter", level = 1 } },
            baseAbilities = new { str = 15, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 },
            proficiencies = new[] { new { type = "Skill", key = "insight", expertise = false, source = "Class" } },
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());

        var spanish = Assert.Single((await OriginAsync(s.Player, hero.Id, "es")).Choices, c => c.Key == Instead);
        Assert.EndsWith(": en lugar de Perspicacia", spanish.Name, StringComparison.Ordinal);
        Assert.Equal("Ya tienes Perspicacia por otra fuente: elige otra en su lugar.", spanish.Note);

        var english = Assert.Single((await OriginAsync(s.Player, hero.Id, null)).Choices, c => c.Key == Instead);
        Assert.EndsWith(": instead of Insight", english.Name, StringComparison.Ordinal);
    }

    private static async Task<OriginChoicesDto> OriginAsync(SignedInUser actor, Guid id, string? acceptLanguage)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/origin-choices");
        if (acceptLanguage is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", acceptLanguage);
        }

        var response = await actor.Client.SendAsync(request);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<OriginChoicesDto>())!;
    }
}
