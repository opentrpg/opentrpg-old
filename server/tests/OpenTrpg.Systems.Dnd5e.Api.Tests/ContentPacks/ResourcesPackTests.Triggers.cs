using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks.ResourcesPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ResourcesPackTests
{
    [Fact]
    public async Task A_new_day_and_the_end_of_a_fight_recover_only_their_own_resources()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, "fighter", 3, FighterScores, I("senda"));
        var url = ItemTestHelpers.Dnd5eCharacterUrl(hero.Id);
        var tide = Resource(hero, I("marea"));
        Assert.Equal(("Custom", TideText), (tide.Recharge, tide.RechargeText));
        Assert.Null(Resource(hero, I("alba")).RechargeText);
        foreach (var key in new[] { "alba", "escena", "marea" })
        {
            await SpendAsync(s, url, Resource(hero, I(key)).Id);
        }

        var party = $"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}";
        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.PostAsJsonAsync($"{party}/party/new-day", new { })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.PostAsJsonAsync($"{party}/party/new-day", new { characterIds = new[] { Guid.Empty } })).StatusCode);
        var day = await s.Dm.Client.PostAsJsonAsync($"{party}/party/new-day", new { characterIds = new[] { hero.Id } });
        Assert.True(day.StatusCode == HttpStatusCode.OK, await day.Content.ReadAsStringAsync());
        Assert.Equal((0, 1, 1), Used(await s.Player.GetCharacterAsync(hero.Id)));

        var added = await s.Dm.Client.PostAsJsonAsync($"{party}/encounter/combatants", new { characterId = hero.Id, initiative = 12 });
        Assert.True(added.StatusCode == HttpStatusCode.OK, await added.Content.ReadAsStringAsync());
        var ended = await s.Dm.Client.PostAsync($"{party}/encounter/end", null);
        Assert.True(ended.StatusCode == HttpStatusCode.OK, await ended.Content.ReadAsStringAsync());
        Assert.Equal((0, 0, 1), Used(await s.Player.GetCharacterAsync(hero.Id)));
    }

    [Fact]
    public async Task The_start_of_a_turn_and_of_a_round_recover_their_own_resources()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, "fighter", 3, FighterScores, I("senda"));
        var url = ItemTestHelpers.Dnd5eCharacterUrl(hero.Id);
        var relay = Resource(hero, I("relevo"));
        Assert.Equal("OutOfTurn", relay.Timing);
        Assert.Equal(["OwnAction", "AllyAction"], relay.Allows);
        Assert.Equal(("Reaction", 0), (Resource(hero, I("quite")).Timing, Resource(hero, I("quite")).Allows.Count));
        Assert.Equal("Any", Resource(hero, I("alba")).Timing);
        await SpendAsync(s, url, relay.Id);
        await SpendAsync(s, url, Resource(hero, I("quite")).Id);

        var encounter = $"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/encounter";
        await PostOkAsync(s, $"{encounter}/combatants", new { characterId = hero.Id, initiative = 5 });
        await PostOkAsync(s, $"{encounter}/combatants", new { creatureIndex = "wolf", initiative = 18 });
        var turns = new List<(int, int)>();
        foreach (var direction in new[] { "next", "next", "spend", "next", "previous" })
        {
            if (direction == "spend")
            {
                await SpendAsync(s, url, relay.Id);
                continue;
            }

            await PostOkAsync(s, $"{encounter}/turn", new { direction });
            var after = await s.Player.GetCharacterAsync(hero.Id);
            turns.Add((Resource(after, I("relevo")).Used, Resource(after, I("quite")).Used));
        }

        Assert.Equal([(1, 1), (0, 1), (1, 0), (1, 0)], turns);
    }

    private static async Task PostOkAsync(CampaignScenario s, string url, object body)
    {
        var response = await s.Dm.Client.PostAsJsonAsync(url, body);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
    }

    private static (int Dawn, int Scene, int Custom) Used(CharacterDetailDto hero) =>
        (Resource(hero, I("alba")).Used, Resource(hero, I("escena")).Used, Resource(hero, I("marea")).Used);
}
