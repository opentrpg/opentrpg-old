using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class RechargeTriggerTests
{
    private static readonly RechargeKind[] Manual = Enum.GetValues<RechargeKind>().Where(k => k != RechargeKind.Custom).ToArray();

    [Fact]
    public void Short_rest_recovers_short_rest_and_every_smaller_trigger()
    {
        var (character, sheet, resources) = Spent();

        character.ShortRest(new Dictionary<string, int>(), sheet, new FixedDice(1), Now);

        Assert.Equal(
            [RechargeKind.ShortRest, RechargeKind.Scene, RechargeKind.TurnStart, RechargeKind.RoundStart, RechargeKind.Initiative],
            Recovered(resources));
    }

    [Fact]
    public void Long_rest_adds_long_rest_but_not_dawn_day_or_session()
    {
        var (character, sheet, resources) = Spent();

        character.LongRest(sheet.HitPointsMax, Now);

        Assert.Equal(
            [RechargeKind.ShortRest, RechargeKind.LongRest, RechargeKind.Scene, RechargeKind.TurnStart, RechargeKind.RoundStart, RechargeKind.Initiative],
            Recovered(resources));
    }

    [Fact]
    public void Scene_new_day_session_and_initiative_recover_their_own_sets()
    {
        Assert.Equal([RechargeKind.Scene, RechargeKind.TurnStart, RechargeKind.RoundStart, RechargeKind.Initiative], After(RechargeScopes.Scene));
        Assert.Equal([RechargeKind.Dawn, RechargeKind.Day], After(RechargeScopes.NewDay));
        Assert.Equal([RechargeKind.Session], After(RechargeScopes.Session));
        Assert.Equal([RechargeKind.TurnStart, RechargeKind.RoundStart, RechargeKind.Initiative], After(RechargeScopes.Initiative));
    }

    [Fact]
    public void A_trigger_name_maps_to_its_scope()
    {
        Assert.Same(RechargeScopes.Session, RechargeScopes.For(RechargeKind.Session));
        Assert.Same(RechargeScopes.NewDay, RechargeScopes.For(RechargeKind.Day));
        Assert.Same(RechargeScopes.TurnStart, RechargeScopes.For(RechargeKind.TurnStart));
        Assert.Same(RechargeScopes.RoundStart, RechargeScopes.For(RechargeKind.RoundStart));
        Assert.Equal([RechargeKind.TurnStart], RechargeScopes.TurnStart);
        Assert.Equal([RechargeKind.RoundStart], RechargeScopes.RoundStart);
        Assert.Empty(RechargeScopes.For(RechargeKind.Custom));
    }

    [Fact]
    public void Recharge_returns_only_the_resources_that_had_uses_spent()
    {
        var character = ActiveCharacter([new ClassEntry("fighter", null, 1)], out _);
        var spent = character.AddManualResource("Amuleto", 2, RechargeKind.Dawn, Now);
        character.AddManualResource("Anillo", 2, RechargeKind.Day, Now);
        character.SpendResource(spent.Id, 2, Now);

        var recharged = character.Recharge(RechargeScopes.NewDay, Now);

        Assert.Equal([spent], recharged);
        Assert.Equal(0, spent.Used);
    }

    [Fact]
    public void Manual_resources_accept_every_recharge_but_custom()
    {
        var character = ActiveCharacter([new ClassEntry("fighter", null, 1)], out _);

        Assert.Equal(Manual, Manual.Select(k => character.AddManualResource($"Recurso {k}", 1, k, Now).Recharge));
        Assert.Throws<DomainException>(() => character.AddManualResource("Otro", 1, RechargeKind.Custom, Now));
    }

    private static List<RechargeKind> After(IReadOnlySet<RechargeKind> scope)
    {
        var (character, _, resources) = Spent();
        character.Recharge(scope, Now);
        return Recovered(resources);
    }

    private static List<RechargeKind> Recovered(IEnumerable<CharacterResource> resources) =>
        resources.Where(r => r.Used == 0).Select(r => r.Recharge).ToList();

    private static (Dnd5eCharacter Character, CharacterSheet Sheet, List<CharacterResource> Resources) Spent()
    {
        var character = ActiveCharacter([new ClassEntry("fighter", null, 1)], out var sheet);
        var resources = Manual.Select(k => character.AddManualResource($"Recurso {k}", 1, k, Now)).ToList();
        foreach (var resource in resources)
        {
            character.SpendResource(resource.Id, 1, Now);
        }

        return (character, sheet, resources);
    }

    private static Dnd5eCharacter ActiveCharacter(IReadOnlyList<ClassEntry> classes, out CharacterSheet sheet)
    {
        var character = NewCharacter(Scores(con: 12), classes);
        sheet = Sheet(character);
        character.Activate(sheet.HitPointsMax, Now);
        return character;
    }
}
