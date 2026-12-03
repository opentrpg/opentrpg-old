using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class SpellSourceTests
{
    private static CharacterSheet Sheet(Dnd5eCharacter character)
    {
        var classes = Classes.Select(c => c.Index == "fighter" ? c with { SpellcastingAbility = "int" } : c).ToList();
        return SheetCalculator.Calculate(new SheetInput(character, classes, null, null, Skills));
    }

    [Fact]
    public void A_class_with_an_ability_but_no_spells_is_not_a_spell_source()
    {
        var character = NewCharacter(Scores(@int: 14), [new ClassEntry("fighter", null, 5)]);

        Assert.Empty(Sheet(character).Spellcasting);
    }

    [Fact]
    public void A_class_that_holds_spells_stays_a_spell_source()
    {
        var character = NewCharacter(Scores(@int: 14), [new ClassEntry("fighter", null, 5)]);
        character.AddSpell("fire-bolt", "fighter", isPrepared: false, alwaysPrepared: true);

        Assert.Equal("fighter", Assert.Single(Sheet(character).Spellcasting).ClassIndex);
    }
}
