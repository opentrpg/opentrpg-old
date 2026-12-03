using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Party;

public partial class EncounterEndpointsTests
{
    [Fact]
    public async Task A_player_sets_the_initiative_of_their_own_character_and_sees_only_theirs()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ItemTestHelpers.ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Héroe");
        await AddAsync(s.Dm, s.CampaignId, new { creatureIndex = "wolf" });
        var fight = await AddAsync(s.Dm, s.CampaignId, new { characterId = hero.Id });
        var mine = fight.Combatants.Single(c => c.CharacterId == hero.Id);

        var waiting = await OwnAsync(await s.Player.Client.GetAsync($"{Url(s.CampaignId)}/mine"));
        var set = await OwnAsync(await s.Player.Client.PutAsJsonAsync($"{Url(s.CampaignId)}/combatants/{mine.Id}/initiative", new { initiative = 17 }));
        var tooHigh = await s.Player.Client.PutAsJsonAsync($"{Url(s.CampaignId)}/combatants/{mine.Id}/initiative", new { initiative = 100 });

        Assert.Equal((mine.Id, (int?)null), (Assert.Single(waiting.Combatants).Id, waiting.Combatants[0].Initiative));
        Assert.Equal(17, Assert.Single(set.Combatants).Initiative);
        Assert.Equal(17, (await GetAsync(s.Dm, s.CampaignId)).Combatants.Single(c => c.Id == mine.Id).Initiative);
        Assert.Equal(HttpStatusCode.BadRequest, tooHigh.StatusCode);
    }

    [Fact]
    public async Task A_player_cannot_set_the_initiative_of_another_combatant_but_a_dm_sets_any()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var theirs = await ItemTestHelpers.ActiveFighterAsync(other, s.Dm, s.CampaignId, "Ajeno");
        var withWolf = await AddAsync(s.Dm, s.CampaignId, new { creatureIndex = "wolf" });
        var fight = await AddAsync(s.Dm, s.CampaignId, new { characterId = theirs.Id });
        var wolf = Assert.Single(withWolf.Combatants);
        var foreign = fight.Combatants.Single(c => c.CharacterId == theirs.Id);

        var onCharacter = await s.Player.Client.PutAsJsonAsync($"{Url(s.CampaignId)}/combatants/{foreign.Id}/initiative", new { initiative = 12 });
        var onCreature = await s.Player.Client.PutAsJsonAsync($"{Url(s.CampaignId)}/combatants/{wolf.Id}/initiative", new { initiative = 12 });
        var outsider = await s.Outsider.Client.PutAsJsonAsync($"{Url(s.CampaignId)}/combatants/{foreign.Id}/initiative", new { initiative = 12 });
        var byDm = await OwnAsync(await s.Dm.Client.PutAsJsonAsync($"{Url(s.CampaignId)}/combatants/{wolf.Id}/initiative", new { initiative = 9 }));

        Assert.Equal((HttpStatusCode.Forbidden, HttpStatusCode.Forbidden, HttpStatusCode.NotFound), (onCharacter.StatusCode, onCreature.StatusCode, outsider.StatusCode));
        Assert.Empty(byDm.Combatants);
        var after = await GetAsync(s.Dm, s.CampaignId);
        Assert.Equal(((int?)9, (int?)null), (after.Combatants.Single(c => c.Id == wolf.Id).Initiative, after.Combatants.Single(c => c.Id == foreign.Id).Initiative));
    }

    private static async Task<OwnEncounterDto> OwnAsync(HttpResponseMessage response)
    {
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<OwnEncounterDto>())!;
    }
}
