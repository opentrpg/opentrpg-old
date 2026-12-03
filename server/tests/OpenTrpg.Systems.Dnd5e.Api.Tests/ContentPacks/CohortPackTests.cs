using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class CohortPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class CohortPackTests(CohortPackApiFactory factory) : IClassFixture<CohortPackApiFactory>
{
    [Fact]
    public async Task A_cohort_gains_a_hit_die_per_owner_level_after_the_first_at_its_average_in_fixed_mode_and_shows_its_archetype()
    {
        var s = await ScenarioAsync();
        var id = await CaptainAsync(s, roll: false);

        var missing = await PutAsync(s.Player, id, "/companion", new { beastIndex = "guard", name = "Brunilda" });
        Assert.Equal(HttpStatusCode.BadRequest, missing.StatusCode);
        Assert.Contains("archetype", await missing.Content.ReadAsStringAsync());
        var detail = await OkAsync(PutAsync(s.Player, id, "/companion", new { beastIndex = "guard", name = "Brunilda", archetype = "escudero" }));

        var feature = detail.CompanionFeature!;
        Assert.Equal(["escudero", "vigia"], feature.Archetypes.Select(a => a.Key));
        Assert.True(feature.AbilityImprovements);
        Assert.Equal([2, 6, 10, 14, 18], feature.Archetypes[0].Features.Select(f => f.Level));
        var cohort = detail.Companion!;
        Assert.Equal(("escudero", 11 + 10 + 2), (cohort.Archetype, cohort.HitPointsMax));
        Assert.Equal(["Beast HP", "Hit dice 2d8 (average)", "(owner:classLevel-1)*self:mod:con"], cohort.Breakdowns["hitPointsMax"].Parts.Select(p => p.Label));
        Assert.Equal(("2d8", false, null as int?), (cohort.HitDice!.Text, cohort.HitDice.Pending, cohort.HitDiceRolled));
        Assert.Equal([2], cohort.Features.Select(f => f.Level));
        Assert.Equal((0, 0), (cohort.Improvements!.Earned, cohort.Improvements.Used));

        var tenth = s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new { classes = new[] { new { classIndex = "fighter", subclassIndex = Subclass, level = 10 } } });
        var grown = (await OkAsync(tenth)).Companion!;
        Assert.Equal((11 + 45 + 9, "9d8"), (grown.HitPointsMax, grown.HitDice!.Text));
        Assert.Equal([2, 6, 10], grown.Features.Select(f => f.Level));
    }

    [Fact]
    public async Task In_roll_mode_the_owner_enters_the_dice_and_gives_an_improvement_for_each_one_gained()
    {
        var s = await ScenarioAsync();
        var id = await CaptainAsync(s, roll: true);
        var body = new { beastIndex = "guard", name = "Brunilda", archetype = "vigia", hitDiceRolled = 17 };
        Assert.Equal(HttpStatusCode.BadRequest, (await PutAsync(s.Player, id, "/companion", body)).StatusCode);
        var cohort = (await OkAsync(PutAsync(s.Player, id, "/companion", body with { hitDiceRolled = 12 }))).Companion!;
        Assert.Equal((11 + 12 + 2, false, 12), (cohort.HitPointsMax, cohort.HitDice!.Pending, cohort.HitDiceRolled));
        var url = $"/companions/{cohort.Id}/improvements";
        Assert.Equal(HttpStatusCode.BadRequest, (await PutAsync(s.Player, id, url, new { bonuses = new { con = 2 } })).StatusCode);

        var leveled = (await LevelUpWithImprovementAsync(s, id)).Companion!;
        Assert.Equal((3, 2, true, 1), (leveled.HitDice!.Count, leveled.HitDice.RolledCount, leveled.HitDice.Pending, leveled.Improvements!.Earned));
        Assert.Equal(11 + 12 + 5 + 3, leveled.HitPointsMax);
        var rolled = (await OkAsync(PutAsync(s.Player, id, "/companion", body with { hitDiceRolled = 17 }))).Companion!;
        Assert.Equal((11 + 17 + 3, false), (rolled.HitPointsMax, rolled.HitDice!.Pending));

        Assert.Equal(HttpStatusCode.BadRequest, (await PutAsync(s.Player, id, url, new { bonuses = new { con = 4 } })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await PutAsync(s.Player, id, url, new { bonuses = new { con = 1 } })).StatusCode);
        var improved = (await OkAsync(PutAsync(s.Player, id, url, new { bonuses = new { con = 1, str = 1 } }))).Companion!;
        Assert.Equal((13, 14, 1), (improved.Abilities["con"], improved.Abilities["str"], improved.Improvements!.Used));
        Assert.Equal(11 + 17 + 3, improved.HitPointsMax);
        Assert.Equal(HttpStatusCode.Forbidden, (await PutAsync(s.Player, id, url, new { bonuses = new { con = 2 } })).StatusCode);
        var moved = (await OkAsync(PutAsync(s.Dm, id, url, new { bonuses = new { con = 2 } }))).Companion!;
        Assert.Equal((14, 11 + 17 + 6), (moved.Abilities["con"], moved.HitPointsMax));
    }
}
