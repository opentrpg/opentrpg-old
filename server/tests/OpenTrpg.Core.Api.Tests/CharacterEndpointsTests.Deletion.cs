using System.Net;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Core.Api.Tests;

public partial class CharacterEndpointsTests
{
    [Fact]
    public async Task Owner_deletes_a_draft_but_only_a_dm_deletes_an_active_character()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var draft = await CreateAsync(s.Player, s.CampaignId, new { name = "Borrable" });
        var active = await CreateAsync(s.Player, s.CampaignId, new { name = "Activo" });
        await SubmitAsync(s.Player, active.Id);
        await ActivateAsync(s.Dm, active.Id);

        Assert.Equal(HttpStatusCode.NoContent, (await s.Player.Client.DeleteAsync(CharacterUrl(draft.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.DeleteAsync(CharacterUrl(active.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await s.Dm.Client.DeleteAsync(CharacterUrl(active.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Dm.Client.GetAsync(CharacterUrl(active.Id))).StatusCode);
        Assert.Empty(await ListChangeRequestsAsync(s.Dm, s.CampaignId, null));
    }

    [Fact]
    public async Task Deleting_a_campaign_deletes_its_characters()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Huérfano" });
        await PatchSheetAsync(s.Player, character.Id, new { classes = new[] { new { classIndex = "barbarian", level = 2 } } });
        await SubmitAsync(s.Player, character.Id);

        var response = await s.Owner.Client.DeleteAsync(s.Url);

        Assert.Equal(HttpStatusCode.NoContent, response.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Owner.Client.GetAsync(CharacterUrl(character.Id))).StatusCode);
    }
}
