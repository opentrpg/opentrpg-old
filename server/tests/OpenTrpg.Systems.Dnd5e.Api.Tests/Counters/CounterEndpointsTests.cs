using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Encounters;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.Counters.CounterPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Counters;

public class CounterEndpointsTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    [Fact]
    public async Task Damage_taken_counts_the_incoming_amount_and_events_add_what_the_counter_listens_to()
    {
        var (s, hero) = await HeroAsync(factory);
        var url = ItemTestHelpers.Dnd5eCharacterUrl(hero.Id);
        var temporary = await s.Player.Client.PatchAsJsonAsync($"{url}/combat", new { temporaryHitPoints = 5 });
        Assert.True(temporary.IsSuccessStatusCode, await temporary.Content.ReadAsStringAsync());

        var damage = await s.Player.Client.PostAsJsonAsync($"{url}/damage", new { amount = 7 });
        Assert.True(damage.IsSuccessStatusCode, await damage.Content.ReadAsStringAsync());
        Assert.Equal(7, Of(await s.Player.GetCharacterAsync(hero.Id)).Value);
        var dealt = await EventAsync(s.Player, hero.Id, "DamageDealt", 4);
        var prevented = await EventAsync(s.Dm, hero.Id, "DamagePrevented", 3);

        Assert.Equal(HttpStatusCode.OK, dealt.StatusCode);
        Assert.Equal(14, Of((await prevented.Content.ReadFromJsonAsync<CharacterDetailDto>())!).Value);
        Assert.Equal(HttpStatusCode.BadRequest, (await EventAsync(s.Player, hero.Id, "DamageTaken", 4)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await EventAsync(s.Player, hero.Id, "DamageDealt", 0)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await EventAsync(s.Outsider, hero.Id, "DamageDealt", 4)).StatusCode);
    }

    [Fact]
    public async Task Manual_values_are_checked_and_a_short_rest_resets_the_counter()
    {
        var (s, hero) = await HeroAsync(factory);
        var url = ItemTestHelpers.Dnd5eCharacterUrl(hero.Id);
        await SetAsync(s.Player, hero.Id, 30);

        var tooHigh = await s.Player.Client.PutAsJsonAsync($"{url}/counters/{Key}", new { value = 101 });
        var unknown = await s.Player.Client.PutAsJsonAsync($"{url}/counters/otro-ejemplo", new { value = 1 });
        var rest = await s.Dm.Client.PostAsJsonAsync($"{url}/rest/short", new { });

        Assert.Equal(HttpStatusCode.BadRequest, tooHigh.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, unknown.StatusCode);
        Assert.True(rest.IsSuccessStatusCode, await rest.Content.ReadAsStringAsync());
        Assert.Equal(0, Of(await s.Player.GetCharacterAsync(hero.Id)).Value);
    }

    [Fact]
    public async Task Encounter_damage_counts_for_the_source_and_idle_rounds_reset_the_counter()
    {
        var (s, hero) = await HeroAsync(factory);
        var encounterUrl = $"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/encounter";
        await s.Dm.Client.PostAsJsonAsync($"{encounterUrl}/combatants", new { characterId = hero.Id, initiative = 20 });
        var added = await s.Dm.Client.PostAsJsonAsync($"{encounterUrl}/combatants", new { creatureIndex = "wolf", initiative = 5 });
        var wolf = (await added.Content.ReadFromJsonAsync<EncounterDto>())!.Combatants.Single(c => c.Kind == "Creature");

        var hit = await s.Dm.Client.PostAsJsonAsync($"{encounterUrl}/hit-points", new[] { new { combatantId = wolf.Id, hitPointsDelta = -6, sourceCharacterId = (Guid?)hero.Id } });
        var stranger = await s.Dm.Client.PostAsJsonAsync($"{encounterUrl}/hit-points", new[] { new { combatantId = wolf.Id, hitPointsDelta = -1, sourceCharacterId = (Guid?)Guid.NewGuid() } });
        Assert.True(hit.IsSuccessStatusCode, await hit.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.BadRequest, stranger.StatusCode);
        Assert.Equal(6, Of(await s.Player.GetCharacterAsync(hero.Id)).Value);

        var values = new List<int>();
        for (var turn = 0; turn < 5; turn++)
        {
            var next = await s.Dm.Client.PostAsJsonAsync($"{encounterUrl}/turn", new { direction = "next" });
            Assert.True(next.IsSuccessStatusCode, await next.Content.ReadAsStringAsync());
            values.Add(Of(await s.Player.GetCharacterAsync(hero.Id)).Value);
        }

        Assert.Equal([6, 6, 6, 6, 0], values);
    }

    [Fact]
    public async Task A_panel_counter_effect_adds_the_rolled_value()
    {
        var (s, hero) = await HeroAsync(factory);
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/class-actions";

        var run = await s.Player.Client.PostAsJsonAsync(url, new { classIndex = "fighter", row = "aullido", @params = new { value = 9 } });
        var missing = await s.Player.Client.PostAsJsonAsync(url, new { classIndex = "fighter", row = "aullido" });
        var outOfRange = await s.Player.Client.PostAsJsonAsync(url, new { classIndex = "fighter", row = "aullido", @params = new { value = 13 } });

        Assert.True(run.IsSuccessStatusCode, await run.Content.ReadAsStringAsync());
        var result = (await run.Content.ReadFromJsonAsync<PanelActionResultDto>())!;
        var effect = Assert.Single(result.Results);
        Assert.Equal(("counter", Key, 9, 9, "2d6"), (effect.Kind, effect.Key, effect.Value, effect.Total, effect.Dice));
        Assert.Equal(9, Of(result.Character).Value);
        var row = Assert.Single(result.Character.Combat.Panels).Rows.Single(r => r.Id == "aullido");
        Assert.Equal(("2d6", 2, 12), (row.Effects![0].Expr, row.Effects[0].Min, row.Effects[0].Max));
        Assert.Equal(HttpStatusCode.BadRequest, missing.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, outOfRange.StatusCode);
    }
}
