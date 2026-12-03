using System.Net;
using System.Net.Http.Json;

namespace OpenTrpg.Core.Api.Tests;

public partial class CharacterEndpointsTests
{
    [Fact]
    public async Task Three_failed_death_saves_kill_and_only_the_dm_returns_the_character_to_life()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Caída" });
        await PatchSheetAsync(s.Player, character.Id, new { classes = new[] { new { classIndex = "fighter", level = 3 } } });
        await ActivateAsync(s.Dm, character.Id);
        var url = Dnd5eCharacterUrl(character.Id);
        await PatchCombatAsync(s.Player, character.Id, new { hitPointsCurrent = 0, deathSaveFailures = 2 });

        var dead = await PatchCombatAsync(s.Player, character.Id, new { deathSaveFailures = 3 });

        Assert.True(dead.IsDead);
        var mark = await s.Player.Client.PatchAsJsonAsync($"{url}/combat", new { deathSaveSuccesses = 1 });
        var undo = await s.Dm.Client.PatchAsJsonAsync($"{url}/combat", new { deathSaveFailures = 2 });
        var heal = await s.Player.Client.PatchAsJsonAsync($"{url}/combat", new { hitPointsCurrent = 10 });
        Assert.Equal(HttpStatusCode.BadRequest, mark.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, undo.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, heal.StatusCode);
        var rested = await PostAsync(s.Dm, $"{url}/rest/long", null);
        Assert.Equal((true, 0, 3), (rested.IsDead, rested.HitPointsCurrent, rested.DeathSaveFailures));

        var byPlayer = await s.Player.Client.PostAsync($"{url}/revive", null);
        Assert.Equal(HttpStatusCode.Forbidden, byPlayer.StatusCode);
        var revived = await PostAsync(s.Dm, $"{url}/revive", null);
        Assert.Equal((false, 1, 0, 0), (revived.IsDead, revived.HitPointsCurrent, revived.DeathSaveSuccesses, revived.DeathSaveFailures));
        var again = await s.Dm.Client.PostAsync($"{url}/revive", null);
        Assert.Equal(HttpStatusCode.BadRequest, again.StatusCode);
    }

    [Fact]
    public async Task The_party_lists_a_dead_character_as_dead()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await CreateAsync(s.Player, s.CampaignId, new { name = "Yacente" });
        await PatchSheetAsync(s.Player, character.Id, new { classes = new[] { new { classIndex = "fighter", level = 1 } } });
        await ActivateAsync(s.Dm, character.Id);
        await PatchCombatAsync(s.Player, character.Id, new { hitPointsCurrent = 0, deathSaveFailures = 3 });

        var party = await s.Dm.Client.GetFromJsonAsync<System.Text.Json.JsonElement>($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party");

        var member = party.GetProperty("characters").EnumerateArray().Single(m => m.GetProperty("id").GetGuid() == character.Id);
        Assert.True(member.GetProperty("isDead").GetBoolean());
    }
}
