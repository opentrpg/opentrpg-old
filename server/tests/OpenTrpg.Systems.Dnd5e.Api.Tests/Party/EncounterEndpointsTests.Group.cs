using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Party;

public partial class EncounterEndpointsTests
{
    [Fact]
    public async Task Several_characters_join_in_one_request_players_as_allies_and_npcs_as_neutrals()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ItemTestHelpers.ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Héroe");
        var npc = await ActiveNpcAsync(s.Dm, s.CampaignId, "Neriane");
        await AddAsync(s.Dm, s.CampaignId, new { characterId = hero.Id });

        var encounter = await AddAsync(s.Dm, s.CampaignId, new { characterIds = new[] { hero.Id, npc } });
        var empty = await s.Dm.Client.PostAsJsonAsync($"{Url(s.CampaignId)}/combatants", new { characterIds = Array.Empty<Guid>() });
        var named = await s.Dm.Client.PostAsJsonAsync($"{Url(s.CampaignId)}/combatants", new { characterIds = new[] { npc }, initiative = 3 });
        var unknown = await s.Dm.Client.PostAsJsonAsync($"{Url(s.CampaignId)}/combatants", new { characterIds = new[] { Guid.NewGuid() } });

        Assert.Equal([("Héroe", "Ally"), ("Neriane", "Neutral")], encounter.Combatants.Select(c => (c.Name, c.Attitude)));
        Assert.Equal((HttpStatusCode.BadRequest, HttpStatusCode.BadRequest, HttpStatusCode.NotFound), (empty.StatusCode, named.StatusCode, unknown.StatusCode));
    }

    private static async Task<Guid> ActiveNpcAsync(SignedInUser dm, Guid campaignId, string name)
    {
        var created = await dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{campaignId}/characters", new { name, ownerUserId = (Guid?)null });
        var id = (await created.Content.ReadFromJsonAsync<IdOnly>())!.Id;
        await dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new { raceIndex = "half-elf" });
        Assert.Equal(HttpStatusCode.OK, (await dm.Client.PostAsync($"{ItemTestHelpers.CharacterUrl(id)}/activate", null)).StatusCode);
        return id;
    }
}
