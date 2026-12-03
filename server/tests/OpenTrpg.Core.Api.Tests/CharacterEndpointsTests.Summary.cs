using System.Net;
using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Api.Tests;

public partial class CharacterEndpointsTests
{
    private static string SummaryUrl(Guid campaignId, Guid id) => $"{CharactersUrl(campaignId)}/{id}";

    [Fact]
    public async Task Summary_of_one_character_matches_its_list_entry_for_each_viewer()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var own = await CreateAsync(s.Player, s.CampaignId, new { name = "Bruna" });
        await PatchSheetAsync(s.Player, own.Id, new { classes = new[] { new { classIndex = "barbarian", level = 1 } } });
        var npc = await CreateAsync(s.Dm, s.CampaignId, new { name = "Posadero", ownerUserId = (Guid?)null });

        await ActivateAsync(s.Dm, own.Id);

        foreach (var (viewer, ids) in new[] { (s.Player, new[] { own.Id }), (other, new[] { own.Id }), (s.Dm, new[] { own.Id, npc.Id }) })
        {
            var list = JsonNode.Parse(await viewer.Client.GetStringAsync(CharactersUrl(s.CampaignId)))!.AsArray();
            foreach (var id in ids)
            {
                var entry = JsonNode.Parse(await viewer.Client.GetStringAsync(SummaryUrl(s.CampaignId, id)));
                var listed = list.Single(c => c!["id"]!.GetValue<Guid>() == id);
                Assert.True(JsonNode.DeepEquals(listed, entry), $"{viewer.Id} {id}: {entry} != {listed}");
            }
        }
    }

    [Fact]
    public async Task Summary_is_hidden_from_outsiders_and_other_campaigns()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Aria" });
        var foreign = await CreateAsync(other.Player, other.CampaignId, new { name = "Ajena" });

        var outsider = await s.Outsider.Client.GetAsync(SummaryUrl(s.CampaignId, character.Id));
        var wrongCampaign = await s.Dm.Client.GetAsync(SummaryUrl(s.CampaignId, foreign.Id));
        var throughOther = await other.Dm.Client.GetAsync(SummaryUrl(other.CampaignId, character.Id));
        var unknown = await s.Player.Client.GetAsync(SummaryUrl(s.CampaignId, Guid.NewGuid()));

        Assert.Equal(HttpStatusCode.NotFound, outsider.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, wrongCampaign.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, throughOther.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, unknown.StatusCode);
    }
}
