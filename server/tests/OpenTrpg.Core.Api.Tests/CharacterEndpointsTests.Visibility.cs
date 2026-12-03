using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Systems.Dnd5e.Application.Party;

namespace OpenTrpg.Core.Api.Tests;

public partial class CharacterEndpointsTests
{
    [Fact]
    public async Task A_player_lists_their_own_characters_and_the_active_ones_of_other_players_only()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var ownDraft = await CreateAsync(s.Player, s.CampaignId, new { name = "Aria" });
        var ownActive = await CreateAsync(s.Player, s.CampaignId, new { name = "Bruna" });
        var otherActive = await CreateAsync(other, s.CampaignId, new { name = "Cora" });
        var otherDraft = await CreateAsync(other, s.CampaignId, new { name = "Dara" });
        var npc = await CreateAsync(s.Dm, s.CampaignId, new { name = "Villain", ownerUserId = (Guid?)null });
        foreach (var id in new[] { ownActive.Id, otherActive.Id, npc.Id })
        {
            await ActivateAsync(s.Dm, id);
        }

        var seen = (await ListAsync(s.Player, s.CampaignId)).Select(c => c.Id).ToHashSet();
        var dmSeen = (await ListAsync(s.Dm, s.CampaignId)).Select(c => c.Id).ToHashSet();

        Assert.Equal(new HashSet<Guid> { ownDraft.Id, ownActive.Id, otherActive.Id }, seen);
        Assert.Equal(new HashSet<Guid> { ownDraft.Id, ownActive.Id, otherActive.Id, otherDraft.Id, npc.Id }, dmSeen);
        foreach (var hidden in new[] { otherDraft.Id, npc.Id })
        {
            Assert.Equal(HttpStatusCode.NotFound, (await s.Player.Client.GetAsync(SummaryUrl(s.CampaignId, hidden))).StatusCode);
        }
    }

    [Fact]
    public async Task Party_actions_without_a_selection_skip_npcs_and_a_selection_reaches_them()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await CreateAsync(s.Player, s.CampaignId, new { name = "Hero" });
        var npc = await CreateAsync(s.Dm, s.CampaignId, new { name = "Villain", ownerUserId = (Guid?)null });
        await ActivateAsync(s.Dm, hero.Id);
        await ActivateAsync(s.Dm, npc.Id);
        var url = $"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level";

        var all = await GrantAsync(s.Dm, url, new { });
        Assert.NotNull(all.Characters.Single(c => c.Id == hero.Id).PendingLevelUpTo);
        Assert.Null(all.Characters.Single(c => c.Id == npc.Id).PendingLevelUpTo);

        var selected = await GrantAsync(s.Dm, url, new { characterIds = new[] { npc.Id } });
        Assert.NotNull(selected.Characters.Single(c => c.Id == npc.Id).PendingLevelUpTo);
    }

    private static async Task<PartyDto> GrantAsync(SignedInUser dm, string url, object body)
    {
        var response = await dm.Client.PostAsJsonAsync(url, body);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<PartyDto>())!;
    }
}
