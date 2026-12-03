using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class GeneratedLevelChoicesApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public sealed partial class GeneratedLevelChoicesPackTests(GeneratedLevelChoicesApiFactory factory) : IClassFixture<GeneratedLevelChoicesApiFactory>
{
    [Fact]
    public async Task A_cantrip_caster_without_slots_gets_its_new_cantrips_and_their_maximum()
    {
        var s = await ScenarioAsync();
        var hero = await HeroAsync(s, "example-tinkerer", 1);
        Assert.Equal(2, Assert.Single(hero.Sheet.Spellcasting).CantripsKnownMax);

        var plan = await PlanAsync(s, hero.Id);

        var cantrips = Assert.Single(plan.Choices, c => c.Kind == "CantripsKnown");
        Assert.Equal(("cantrips", 1), (cantrips.Key, cantrips.Choose));
        Assert.Contains(cantrips.Options, o => o.Index == "fire-bolt");
    }

    [Fact]
    public async Task A_level_that_gains_nothing_repeats_no_note_from_an_earlier_level()
    {
        var s = await ScenarioAsync();
        s.Player.Client.DefaultRequestHeaders.AcceptLanguage.ParseAdd("es");
        var duelist = await HeroAsync(s, "example-duelist", 1);
        var fencer = await HeroAsync(s, "example-fencer", 1);
        Assert.Equal((1, "Un estilo más."), ((await StyleAsync(s, duelist.Id)).Choose, (await StyleAsync(s, fencer.Id)).Note));

        var swap = Assert.Single((await PlanAsync(s, duelist.Id)).Choices);
        Assert.Equal(("style", 0, "everyLevel", string.Empty), (swap.Key, swap.Choose, swap.Replace?.Policy, swap.Note));
        Assert.Empty((await PlanAsync(s, fencer.Id)).Choices);
    }
}
