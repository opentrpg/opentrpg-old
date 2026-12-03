using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class CharacterStateTests
{
    [Fact]
    public void A_state_replaces_the_ones_it_clears_and_a_long_rest_ends_them_all()
    {
        var character = NewCharacter(classes: [new ClassEntry("barbarian", null, 3)]);

        character.StartState("reckless", "barbarian", 1, [], Now);
        character.StartState("raging", "barbarian", 10, ["reckless"], Now);

        Assert.Equal([new CharacterState("raging", "barbarian", 10)], character.States);

        character.EndState("raging", Now);
        Assert.Empty(character.States);

        character.StartState("raging", "barbarian", 10, [], Now);
        character.LongRest(20, Now);
        Assert.False(character.HasState("raging"));
    }
}
