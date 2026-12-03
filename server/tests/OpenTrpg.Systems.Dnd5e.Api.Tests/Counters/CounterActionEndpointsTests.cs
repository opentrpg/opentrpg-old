using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.Counters.CounterActionPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Counters;

public class CounterActionEndpointsTests(CatalogApiFactory factory) : IClassFixture<CatalogApiFactory>
{
    [Fact]
    public async Task A_race_trait_action_reaches_the_wire_with_its_range_timing_and_uses()
    {
        var (_, hero) = await HeroAsync(factory);

        var actions = hero.Combat.CounterActions;
        Assert.Equal([Strike, Calm], actions.Select(a => a.Key));
        var strike = actions[0];
        Assert.Equal(("Golpe de ejemplo", Counter, "4d6", "4d6", 4, 24, "BonusAction"), (strike.Name, strike.Counter, strike.Add, strike.Expr, strike.Min, strike.Max, strike.Timing));
        Assert.Equal((1, 1, "ShortRest"), (strike.Uses!.Current, strike.Uses.Max, strike.Uses.Recharge));
        Assert.Equal(("2", 2, 2, "Free"), (actions[1].Expr, actions[1].Min, actions[1].Max, actions[1].Timing));
        Assert.Null(actions[1].Uses);
    }

    [Fact]
    public async Task Running_an_action_spends_a_use_adds_the_roll_and_a_short_rest_recharges_it()
    {
        var (s, hero) = await HeroAsync(factory);

        var run = await RunAsync(s.Player, hero.Id, Strike, 15);
        Assert.True(run.IsSuccessStatusCode, await run.Content.ReadAsStringAsync());
        var result = (await run.Content.ReadFromJsonAsync<CounterActionResultDto>())!;
        Assert.Equal((Strike, Counter, 15, 15, "4d6"), (result.Key, result.Counter, result.Value, result.Total, result.Dice));
        Assert.Equal(15, Assert.Single(result.Character.Combat.Counters).Value);
        Assert.Equal(0, result.Character.Combat.CounterActions[0].Uses!.Current);
        Assert.Equal(HttpStatusCode.BadRequest, (await RunAsync(s.Player, hero.Id, Strike, 10)).StatusCode);

        var rest = await s.Dm.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/rest/short", new { });
        Assert.True(rest.IsSuccessStatusCode, await rest.Content.ReadAsStringAsync());
        Assert.Equal(1, (await s.Player.GetCharacterAsync(hero.Id)).Combat.CounterActions[0].Uses!.Current);
        Assert.Equal(HttpStatusCode.OK, (await RunAsync(s.Dm, hero.Id, Strike, 4)).StatusCode);
    }

    [Fact]
    public async Task A_fixed_add_needs_no_roll_and_the_total_stops_at_the_counter_maximum()
    {
        var (s, hero) = await HeroAsync(factory);
        await RunAsync(s.Player, hero.Id, Strike, 17);

        var first = (await (await RunAsync(s.Player, hero.Id, Calm)).Content.ReadFromJsonAsync<CounterActionResultDto>())!;
        var second = (await (await RunAsync(s.Player, hero.Id, Calm)).Content.ReadFromJsonAsync<CounterActionResultDto>())!;

        Assert.Equal((2, 19), (first.Value, first.Total));
        Assert.Equal((2, 20), (second.Value, second.Total));
    }

    [Fact]
    public async Task Rolls_outside_the_range_unknown_actions_and_strangers_are_refused()
    {
        var (s, hero) = await HeroAsync(factory);

        Assert.Equal(HttpStatusCode.BadRequest, (await RunAsync(s.Player, hero.Id, Strike)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await RunAsync(s.Player, hero.Id, Strike, 25)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await RunAsync(s.Player, hero.Id, "brio-ejemplo-otra", 5)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await RunAsync(s.Outsider, hero.Id, Calm)).StatusCode);
        Assert.Equal(1, (await s.Player.GetCharacterAsync(hero.Id)).Combat.CounterActions[0].Uses!.Current);
    }
}
