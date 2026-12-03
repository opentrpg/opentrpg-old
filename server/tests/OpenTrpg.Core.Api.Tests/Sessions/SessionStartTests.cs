using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Sessions;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Core.Api.Tests.Sessions;

[Collection(CatalogCollection.Name)]
public sealed class SessionStartTests(CatalogApiFactory factory)
{
    [Fact]
    public async Task Only_the_first_start_of_a_session_recovers_the_session_resources()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var hero = await ItemTestHelpers.ActiveFighterAsync(scenario.Player, scenario.Dm, scenario.CampaignId, "Inicio");
        var charm = await AddSpentAsync(scenario.Player, hero.Id, "Talismán", "Session");
        var ring = await AddSpentAsync(scenario.Player, hero.Id, "Anillo", "LongRest");
        var session = await scenario.Dm.CreateSessionAsync(scenario.CampaignId);
        var url = $"/api/v1/sessions/{session.Id}/start";
        Assert.Null(session.StartedAt);

        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.PostAsync(url, null)).StatusCode);
        var started = await StartAsync(scenario.Dm, url);
        Assert.NotNull(started.StartedAt);
        Assert.Equal((0, 1), Used(await scenario.Player.GetCharacterAsync(hero.Id), charm, ring));

        await scenario.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/resources/{charm}/spend", new { amount = 1 });
        var again = await StartAsync(scenario.Dm, url);
        Assert.Equal(started.StartedAt, again.StartedAt);
        Assert.Equal((1, 1), Used(await scenario.Player.GetCharacterAsync(hero.Id), charm, ring));

        var cancelled = await scenario.Dm.CreateSessionAsync(scenario.CampaignId);
        await scenario.Dm.Client.PatchAsJsonAsync($"/api/v1/sessions/{cancelled.Id}", new { status = "Cancelled" });
        Assert.Equal(HttpStatusCode.Conflict, (await scenario.Dm.Client.PostAsync($"/api/v1/sessions/{cancelled.Id}/start", null)).StatusCode);
    }

    private static async Task<SessionDto> StartAsync(SignedInUser dm, string url)
    {
        var response = await dm.Client.PostAsync(url, null);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<SessionDto>())!;
    }

    private static async Task<Guid> AddSpentAsync(SignedInUser owner, Guid characterId, string name, string recharge)
    {
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(characterId)}/resources";
        var created = await owner.Client.PostAsJsonAsync(url, new { name, max = 1, recharge });
        Assert.Equal(HttpStatusCode.Created, created.StatusCode);
        var id = (await created.Content.ReadFromJsonAsync<CharacterResourceDto>())!.Id;
        Assert.Equal(HttpStatusCode.OK, (await owner.Client.PostAsJsonAsync($"{url}/{id}/spend", new { amount = 1 })).StatusCode);
        return id;
    }

    private static (int, int) Used(Application.Characters.CharacterDetailDto hero, Guid first, Guid second) =>
        (hero.Resources.Single(r => r.Id == first).Used, hero.Resources.Single(r => r.Id == second).Used);
}
