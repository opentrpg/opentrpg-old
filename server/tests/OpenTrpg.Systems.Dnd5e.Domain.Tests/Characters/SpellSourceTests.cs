using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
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

    [Fact]
    public void A_class_that_only_knows_cantrips_at_its_level_is_a_spell_source()
    {
        var definition = new ClassDefinition { Index = "lookout", Name = "Lookout", HitDie = 8, SpellcastingAbility = "int" };
        var levels = new[] { new ClassLevel { Index = "lookout-1", ClassIndex = "lookout", Level = 1, CantripsKnown = 2 } };
        var character = NewCharacter(Scores(@int: 14), [new ClassEntry("lookout", null, 1)]);

        var sheet = SheetCalculator.Calculate(new SheetInput(character, [ClassInfo.From(definition, levels)], null, null, Skills));

        Assert.Equal(0, Assert.Single(sheet.Spellcasting).MaxSpellLevel);
    }
}
