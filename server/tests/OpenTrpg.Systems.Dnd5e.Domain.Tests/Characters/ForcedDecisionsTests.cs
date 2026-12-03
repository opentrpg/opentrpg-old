using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class ForcedDecisionsTests
{
    [Fact]
    public void A_resource_that_rolls_after_long_rests_is_pending_until_its_values_are_written()
    {
        var wizard = NewCharacter(Scores(@int: 16), [new ClassEntry("wizard", null, 2)]);
        var sheet = Sheet(wizard);
        wizard.SyncAutoResources([new ResourceTemplate("portent", "Portent", 2, ResourceRecharge.LongRest) { RollOnRest = new RollOnRest(20, 2, RestKind.Long) }]);
        var portent = wizard.Resources.Single();

        Assert.True(portent.RollsPending);
        Assert.True(wizard.RestRollsPending);
        Assert.Throws<DomainException>(() => wizard.RecordResourceRolls(portent.Id, [14], Now));
        Assert.Throws<DomainException>(() => wizard.RecordResourceRolls(portent.Id, [14, 21], Now));
        wizard.RecordResourceRolls(portent.Id, [14, 3], Now);
        Assert.Equal([14, 3], portent.Rolls);
        Assert.False(portent.RollsPending);

        wizard.ShortRest(new Dictionary<string, int>(), sheet, new FixedDice(1), Now);
        Assert.False(portent.RollsPending);

        wizard.LongRest(sheet.HitPointsMax, Now);
        Assert.Empty(portent.Rolls);
        Assert.True(portent.RollsPending);

        wizard.RecordResourceRolls(portent.Id, [1, 20], Now);
        wizard.SyncAutoResources([new ResourceTemplate("portent", "Portent", 2, ResourceRecharge.LongRest) { RollOnRest = new RollOnRest(20, 2, RestKind.Long) }]);
        Assert.Equal([1, 20], portent.Rolls);

        var plain = NewCharacter();
        plain.SyncAutoResources([new ResourceTemplate("rage", "Rage", 2, ResourceRecharge.LongRest)]);
        Assert.Throws<DomainException>(() => plain.RecordResourceRolls(plain.Resources.Single().Id, [1], Now));
    }

    [Theory]
    [InlineData("d20", 20)]
    [InlineData("1d6", 6)]
    [InlineData("D8", 8)]
    [InlineData("d7", null)]
    [InlineData("20", null)]
    public void Roll_dice_are_parsed(string dice, int? die) => Assert.Equal(die, RollOnRest.ParseDie(dice));

    [Fact]
    public void Option_resources_read_their_roll_on_rest()
    {
        var resource = LevelChoiceJson.ParseResource("""{"key":"omen","name":"Omen","max":2,"recharge":"LongRest","rollOnRest":{"dice":"d20","count":2,"rest":"long"}}""");

        Assert.Equal(new RollOnRest(20, 2, RestKind.Long), resource!.RollOnRest);
        Assert.Null(LevelChoiceJson.ParseResource("""{"key":"omen","name":"Omen","max":2,"rollOnRest":{"dice":"d3","count":2,"rest":"long"}}""")!.RollOnRest);
    }

    private static Dnd5eCharacter ActiveCleric(out CharacterSheet sheet)
    {
        var character = NewCharacter(Scores(con: 16, wis: 16), [new ClassEntry("cleric", null, 10)]);
        sheet = Sheet(character);
        character.Activate(sheet.HitPointsMax, Now);
        return character;
    }

    private static Dnd5eCharacter WithResources(Dnd5eCharacter character)
    {
        character.SyncAutoResources(ClassResourceRules.ForClasses(character.Classes, Sheet(character).AbilityModifiers));
        return character;
    }

    private static CharacterSheet SheetWithChoices(Dnd5eCharacter character, RaceInfo race) =>
        SheetCalculator.Calculate(new SheetInput(character, Classes, race, null, Skills, null, ChoiceEffects.Build(character, _ => null)));
}
