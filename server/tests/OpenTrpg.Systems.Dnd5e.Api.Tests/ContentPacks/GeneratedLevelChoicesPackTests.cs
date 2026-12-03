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
}
