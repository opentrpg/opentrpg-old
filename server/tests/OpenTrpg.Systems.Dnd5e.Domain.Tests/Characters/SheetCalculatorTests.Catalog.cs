using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class SheetCalculatorTests
{
    [Fact]
    public void Character_without_classes_has_level_0()
    {
        var sheet = Sheet(NewCharacter());

        Assert.Equal(0, sheet.TotalLevel);
        Assert.Equal(2, sheet.ProficiencyBonus);
        Assert.Equal(0, sheet.HitPointsMax);
        Assert.Empty(sheet.HitDice);
        Assert.Equal(10, sheet.ArmorClass);
    }

    [Fact]
    public void Hit_dice_remaining_subtract_the_spent_ones()
    {
        var character = NewCharacter(Scores(con: 12), [new ClassEntry("fighter", null, 3)]);
        character.ShortRest(new Dictionary<string, int> { ["fighter"] = 2 }, Sheet(character), new FixedDice(1), Now);

        Assert.Equal(new HitDiceValue("fighter", 10, 3, 1), Sheet(character).HitDice.Single());
    }

    [Fact]
    public void Missing_class_info_is_a_programming_error()
    {
        var character = NewCharacter(classes: [new ClassEntry("sorcerer", null, 1)]);

        Assert.Throws<ArgumentException>(() => Sheet(character));
    }

    [Fact]
    public void Class_info_is_built_from_the_catalog()
    {
        var definition = new ClassDefinition { Index = "wizard", Name = "Wizard", HitDie = 6, SpellcastingAbility = "int", IsSpellcaster = true, SpellcastingLevel = 1 };
        var levels = new[]
        {
            new ClassLevel { Index = "wizard-1", ClassIndex = "wizard", Level = 1, SpellSlots = [2, 0, 0, 0, 0, 0, 0, 0, 0] },
            new ClassLevel { Index = "cleric-1", ClassIndex = "cleric", Level = 1, SpellSlots = [9, 9, 9, 9, 9, 9, 9, 9, 9] },
        };

        var info = ClassInfo.From(definition, levels);

        Assert.Equal(2, info.SlotsByLevel(1)[0]);
        Assert.Equal(0, info.SlotsByLevel(2)[0]);
        Assert.Equal(6, info.HitDie);
    }

    [Fact]
    public void A_class_that_casts_from_level_two_has_no_spellcasting_nor_prepared_maximum_at_level_one()
    {
        var definition = new ClassDefinition { Index = "warden", Name = "Warden", HitDie = 10, SpellcastingAbility = "wis", IsSpellcaster = true, SpellcastingLevel = 2, SpellPreparation = "prepared" };
        var levels = Enumerable.Range(1, 3)
            .Select(l => new ClassLevel { Index = $"warden-{l}", ClassIndex = "warden", Level = l, SpellSlots = [l == 1 ? 0 : 2, 0, 0, 0, 0, 0, 0, 0, 0] })
            .ToList();
        var info = ClassInfo.From(definition, levels);
        CharacterSheet SheetAt(int level) => SheetCalculator.Calculate(new SheetInput(NewCharacter(Scores(wis: 16), [new ClassEntry("warden", null, level)]), [info], null, null, Skills));

        Assert.Equal(2, info.SpellcastingFromLevel);
        Assert.Empty(SheetAt(1).Spellcasting);
        Assert.Equal(4, Assert.Single(SheetAt(2).Spellcasting).PreparedMax);
    }

    [Fact]
    public void Race_info_parses_the_catalog_bonuses()
    {
        var race = new RaceDefinition { Index = "dwarf", Name = "Dwarf", Speed = 25, AbilityBonusesJson = """[{"ability":"con","bonus":2}]""" };

        var info = RaceInfo.From(race);

        Assert.Equal(25, info.Speed);
        Assert.Equal(new AbilityBonus("con", 2), Assert.Single(info.AbilityBonuses));
    }

    [Fact]
    public void Multiclass_table_matches_the_srd()
    {
        Assert.Equal([2, 0, 0, 0, 0, 0, 0, 0, 0], SpellSlotTables.MulticlassSlots(1));
        Assert.Equal([4, 3, 3, 3, 2, 1, 1, 1, 1], SpellSlotTables.MulticlassSlots(17));
        Assert.Equal([4, 3, 3, 3, 3, 2, 2, 1, 1], SpellSlotTables.MulticlassSlots(20));
    }
}
