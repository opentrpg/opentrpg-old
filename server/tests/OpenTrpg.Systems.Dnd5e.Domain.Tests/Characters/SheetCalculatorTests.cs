using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class SheetCalculatorTests
{
    [Fact]
    public void Barbarian_1_with_Str_16_Con_14_has_14_hp_and_unarmored_defense()
    {
        var character = NewCharacter(Scores(str: 16, dex: 14, con: 14), [new ClassEntry("barbarian", null, 1)]);

        var sheet = Sheet(character);

        Assert.Equal(14, sheet.HitPointsMax);
        Assert.Equal(10 + 2 + 2, sheet.ArmorClass);
        Assert.Equal(1, sheet.TotalLevel);
        Assert.Equal(2, sheet.ProficiencyBonus);
        Assert.Equal(new AbilityValue(16, 3, false), sheet.Abilities["str"]);
        Assert.Equal(new HitDiceValue("barbarian", 12, 1, 1), Assert.Single(sheet.HitDice));
        Assert.Empty(sheet.Spellcasting);
        Assert.All(sheet.SpellSlotsMax, s => Assert.Equal(0, s));
    }

    [Fact]
    public void Wizard_5_with_Int_18_has_dc_15_attack_7_and_full_caster_slots()
    {
        var character = NewCharacter(Scores(@int: 18), [new ClassEntry("wizard", null, 5)]);

        var sheet = Sheet(character);

        var casting = Assert.Single(sheet.Spellcasting);
        Assert.Equal(new SpellcastingValue("wizard", "int", 15, 7, 9) { MaxSpellLevel = 3 }, casting);
        Assert.Equal([4, 3, 2, 0, 0, 0, 0, 0, 0], sheet.SpellSlotsMax);
        Assert.Equal(3, sheet.SpellSlotMax(2));
        Assert.Null(sheet.PactMagic);
        Assert.Equal(0, sheet.SpellSlotMax(SpellSlotState.PactLevel));
    }

    [Fact]
    public void Paladin_4_wizard_2_uses_the_multiclass_table_at_caster_level_4()
    {
        var character = NewCharacter(Scores(@int: 14, cha: 16), [new ClassEntry("paladin", null, 4), new ClassEntry("wizard", null, 2)]);

        var sheet = Sheet(character);

        Assert.Equal(4, sheet.MulticlassCasterLevel);
        Assert.Equal([4, 3, 0, 0, 0, 0, 0, 0, 0], sheet.SpellSlotsMax);
        Assert.Equal(["paladin", "wizard"], sheet.Spellcasting.Select(s => s.ClassIndex));
        Assert.Equal(3 + 4 / 2, sheet.Spellcasting[0].PreparedMax);
        Assert.Equal(2 + 2, sheet.Spellcasting[1].PreparedMax);
    }

    [Fact]
    public void Single_half_caster_uses_its_own_table()
    {
        var character = NewCharacter(Scores(cha: 14), [new ClassEntry("paladin", null, 5)]);

        Assert.Equal([4, 2, 0, 0, 0, 0, 0, 0, 0], Sheet(character).SpellSlotsMax);
    }

    [Fact]
    public void Warlock_3_has_two_pact_slots_of_level_2()
    {
        var character = NewCharacter(Scores(cha: 16), [new ClassEntry("warlock", null, 3)]);

        var sheet = Sheet(character);

        Assert.Equal(new PactMagicValue(2, 2), sheet.PactMagic);
        Assert.Equal(2, sheet.SpellSlotMax(SpellSlotState.PactLevel));
        Assert.All(sheet.SpellSlotsMax, s => Assert.Equal(0, s));
        Assert.Equal(new SpellcastingValue("warlock", "cha", 13, 5, null) { MaxSpellLevel = 2 }, Assert.Single(sheet.Spellcasting));
    }

    [Fact]
    public void Warlock_levels_do_not_merge_into_the_multiclass_table()
    {
        var character = NewCharacter(classes: [new ClassEntry("wizard", null, 3), new ClassEntry("warlock", null, 2)]);

        var sheet = Sheet(character);

        Assert.Equal([4, 2, 0, 0, 0, 0, 0, 0, 0], sheet.SpellSlotsMax);
        Assert.Equal(new PactMagicValue(1, 2), sheet.PactMagic);
    }

    [Fact]
    public void Hit_points_max_override_replaces_the_calculated_value()
    {
        var character = NewCharacter(
            Scores(con: 14),
            [new ClassEntry("fighter", null, 3)],
            overrides: [new OverrideEntry(OverrideFields.HitPointsMax, 40, "Tiradas reales")]);

        var sheet = Sheet(character);

        Assert.Equal(40, sheet.HitPointsMax);
        Assert.Equal([OverrideFields.HitPointsMax], sheet.OverriddenFields);
        Assert.True(sheet.IsOverridden(OverrideFields.HitPointsMax));
    }

    [Fact]
    public void Manual_hp_mode_takes_the_override()
    {
        var character = NewCharacter(classes: [new ClassEntry("fighter", null, 3)], overrides: [new OverrideEntry(OverrideFields.HitPointsMax, 31)]);
        character.SetHpMode(HpMode.Manual, Now);

        Assert.Equal(31, Sheet(character).HitPointsMax);
    }

    [Fact]
    public void Average_hit_points_add_half_die_plus_one_per_extra_level_across_classes()
    {
        var character = NewCharacter(Scores(con: 14), [new ClassEntry("fighter", null, 2), new ClassEntry("wizard", null, 1)]);

        Assert.Equal(26, Sheet(character).HitPointsMax);
    }

    [Fact]
    public void Each_level_gives_at_least_one_hit_point()
    {
        var character = NewCharacter(Scores(con: 1), [new ClassEntry("wizard", null, 3)]);

        Assert.Equal(3, Sheet(character).HitPointsMax);
    }

}
