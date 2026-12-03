using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.OriginChoices;

public partial class FirstClassChoicesEndpointsTests
{
    private static string Url(Guid id) => $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/origin-choices";

    private static async Task<CharacterDetailDto> DraftAsync(CampaignScenario s, string classIndex, int level, object scores, object[]? proficiencies = null)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, classIndex);
        await PatchSheetAsync(s.Player, character.Id, new
        {
            classes = new[] { new { classIndex, level } },
            baseAbilities = scores,
            applyRacialBonuses = false,
            proficiencies = proficiencies ?? [],
        });
        return await s.Player.GetCharacterAsync(character.Id);
    }

    private static async Task PatchSheetAsync(SignedInUser actor, Guid id, object patch)
    {
        var response = await actor.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", patch);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
    }

    private static async Task<OriginChoicesDto> OriginAsync(SignedInUser actor, Guid id)
    {
        var response = await actor.Client.GetAsync(Url(id));
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<OriginChoicesDto>())!;
    }

    private static Task<HttpResponseMessage> SaveAsync(SignedInUser actor, Guid id, params object[] choices) =>
        actor.Client.PutAsJsonAsync(Url(id), new { choices });

    private static async Task<OriginChoicesDto> SaveOkAsync(SignedInUser actor, Guid id, params object[] choices)
    {
        var response = await SaveAsync(actor, id, choices);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<OriginChoicesDto>())!;
    }

    private static async Task GrantAsync(CampaignScenario s, Guid id)
    {
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { id } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
    }

    private static async Task<LevelUpPlanDto> PlanAsync(SignedInUser actor, Guid id)
    {
        var response = await actor.Client.GetAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<LevelUpPlanDto>())!;
    }

    private static async Task<CharacterDetailDto> ApplyLevelUpAsync(SignedInUser actor, Guid id, object body)
    {
        var response = await actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up", body);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
