using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class SheetCalculatorTests
{
    [Fact]
    public void Chain_mail_without_dex_plus_shield_is_18()
    {
        var character = NewCharacter(Scores(dex: 14), [new ClassEntry("fighter", null, 1)]);

        var sheet = Sheet(character, gear: new EquippedGear(16, AddDexModifier: false, MaxDexBonus: null, HasShield: true));

        Assert.Equal(18, sheet.ArmorClass);
    }

    [Fact]
    public void Medium_armor_caps_the_dex_bonus()
    {
        var character = NewCharacter(Scores(dex: 16), [new ClassEntry("fighter", null, 1)]);

        Assert.Equal(16, Sheet(character, gear: new EquippedGear(14, true, 2, false)).ArmorClass);
        Assert.Equal(15, Sheet(character, gear: new EquippedGear(12, true, null, false)).ArmorClass);
    }

    [Fact]
    public void Barbarian_unarmored_defense_does_not_apply_with_armor()
    {
        var character = NewCharacter(Scores(dex: 14, con: 16), [new ClassEntry("barbarian", null, 1)]);

        Assert.Equal(15, Sheet(character).ArmorClass);
        Assert.Equal(17, Sheet(character, gear: EquippedGear.None with { HasShield = true }).ArmorClass);
        Assert.Equal(13, Sheet(character, gear: new EquippedGear(11, true, null, false)).ArmorClass);
    }

    [Fact]
    public void Monk_unarmored_defense_needs_no_shield()
    {
        var character = NewCharacter(Scores(dex: 16, wis: 14), [new ClassEntry("monk", null, 1)]);

        Assert.Equal(15, Sheet(character).ArmorClass);
        Assert.Equal(15, Sheet(character, gear: EquippedGear.None with { HasShield = true }).ArmorClass);
    }

    [Fact]
    public void Armor_class_override_replaces_everything()
    {
        var character = NewCharacter(classes: [new ClassEntry("fighter", null, 1)], overrides: [new OverrideEntry(OverrideFields.ArmorClass, 21)]);

        Assert.Equal(21, Sheet(character, gear: new EquippedGear(16, false, null, true)).ArmorClass);
    }

    [Fact]
    public void Racial_bonuses_add_race_and_subrace_unless_disabled()
    {
        var character = NewCharacter(Scores(con: 14, wis: 12), [new ClassEntry("fighter", null, 1)]);

        var sheet = Sheet(character, Dwarf, HillDwarf);
        Assert.Equal(new AbilityValue(16, 3, false), sheet.Abilities["con"]);
        Assert.Equal(new AbilityValue(13, 1, false), sheet.Abilities["wis"]);
        Assert.Equal(25, sheet.Speed);
        Assert.Equal(13, sheet.HitPointsMax);

        character.ApplySheetEdit(new SheetEdit { ApplyRacialBonuses = false }, Now);
        Assert.Equal(14, Sheet(character, Dwarf, HillDwarf).Abilities["con"].Score);
    }

    [Fact]
    public void Ability_override_replaces_the_final_score_and_feeds_derived_values()
    {
        var character = NewCharacter(Scores(dex: 10), [new ClassEntry("fighter", null, 1)], overrides: [new OverrideEntry(OverrideFields.Ability("dex"), 18)]);

        var sheet = Sheet(character, Dwarf);

        Assert.Equal(new AbilityValue(18, 4, true), sheet.Abilities["dex"]);
        Assert.Equal(4, sheet.Initiative);
        Assert.Equal(14, sheet.ArmorClass);
    }

    [Fact]
    public void Proficiency_bonus_override_feeds_skills_and_spellcasting()
    {
        var character = NewCharacter(
            Scores(@int: 16),
            [new ClassEntry("wizard", null, 1)],
            [new ProficiencyEntry(ProficiencyType.Skill, "stealth")],
            [new OverrideEntry(OverrideFields.ProficiencyBonus, 4), new OverrideEntry(OverrideFields.SpellSaveDc, 20)]);

        var sheet = Sheet(character);

        Assert.Equal(4, sheet.ProficiencyBonus);
        Assert.Equal(4, sheet.Skills.Single(s => s.Index == "stealth").Value);
        Assert.Equal(20, sheet.Spellcasting[0].SaveDc);
        Assert.Equal(7, sheet.Spellcasting[0].AttackBonus);
        Assert.Equal([OverrideFields.ProficiencyBonus, OverrideFields.SpellSaveDc], sheet.OverriddenFields);
    }

    [Fact]
    public void Speed_defaults_to_30_without_race_and_can_be_overridden()
    {
        Assert.Equal(30, Sheet(NewCharacter()).Speed);
        Assert.Equal(35, Sheet(NewCharacter(overrides: [new OverrideEntry(OverrideFields.Speed, 35)]), Dwarf).Speed);
    }

    [Fact]
    public void Armor_whose_strength_requirement_is_not_met_reduces_speed_by_10()
    {
        var chainMail = EquippedGear.FromEquipped([TestItems.Effective(TestItems.ChainMail)]);

        var weak = Sheet(NewCharacter(Scores(str: 10), [new ClassEntry("fighter", null, 1)]), gear: chainMail);
        var strong = Sheet(NewCharacter(Scores(str: 13), [new ClassEntry("fighter", null, 1)]), gear: chainMail);

        Assert.Equal(20, weak.Speed);
        Assert.Contains(weak.Breakdowns["speed"].Parts, p => p.Source == BreakdownSources.Armor && p.Value == -10 && p.Label == "Chain Mail (Strength under 13)");
        Assert.Equal(30, strong.Speed);
        Assert.DoesNotContain(strong.Breakdowns["speed"].Parts, p => p.Source == BreakdownSources.Armor);
    }

    [Fact]
    public void A_grant_that_ignores_armor_strength_keeps_the_speed()
    {
        var chainMail = EquippedGear.FromEquipped([TestItems.Effective(TestItems.ChainMail)]);
        var character = NewCharacter(Scores(str: 8), [new ClassEntry("fighter", null, 1)]);
        var sturdy = Dwarf with { Grants = OptionGrants.None with { IgnoreArmorStrength = true } };

        var sheet = Sheet(character, sturdy, gear: chainMail);

        Assert.Equal(25, sheet.Speed);
        Assert.DoesNotContain(sheet.Breakdowns["speed"].Parts, p => p.Source == BreakdownSources.Armor);
        Assert.Equal(15, Sheet(character, Dwarf, gear: chainMail).Speed);
    }
}
