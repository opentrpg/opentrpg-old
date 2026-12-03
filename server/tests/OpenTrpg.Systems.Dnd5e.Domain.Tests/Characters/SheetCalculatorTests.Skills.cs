using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class SheetCalculatorTests
{
    [Fact]
    public void Rogue_1_with_stealth_expertise_and_Dex_16_has_plus_7()
    {
        var character = NewCharacter(
            Scores(dex: 16),
            [new ClassEntry("rogue", null, 1)],
            [new ProficiencyEntry(ProficiencyType.Skill, "stealth", Expertise: true, ProficiencySource.Class)]);

        var sheet = Sheet(character);

        var stealth = sheet.Skills.Single(s => s.Index == "stealth");
        Assert.Equal(new SkillValue("stealth", "Stealth", "dex", 7, true, true, false), stealth);
        Assert.Equal(3, sheet.Skills.Single(s => s.Index == "acrobatics").Value);
        Assert.Equal(3, sheet.Initiative);
    }

    [Fact]
    public void Dataset_style_proficiency_keys_are_recognised()
    {
        var character = NewCharacter(
            Scores(str: 14),
            [new ClassEntry("fighter", null, 1)],
            [new ProficiencyEntry(ProficiencyType.Skill, "skill-athletics"), new ProficiencyEntry(ProficiencyType.SavingThrow, "saving-throw-str")]);

        var sheet = Sheet(character);

        Assert.Equal(4, sheet.Skills.Single(s => s.Index == "athletics").Value);
        Assert.Equal(new SavingThrowValue(4, true, false), sheet.SavingThrows["str"]);
    }

    [Fact]
    public void Passive_perception_is_10_plus_perception()
    {
        var character = NewCharacter(Scores(wis: 14), [new ClassEntry("cleric", null, 1)], [new ProficiencyEntry(ProficiencyType.Skill, "perception")]);

        Assert.Equal(14, Sheet(character).PassivePerception);
    }

    [Fact]
    public void Passive_perception_follows_overrides()
    {
        var withSkillOverride = NewCharacter(Scores(wis: 14), [new ClassEntry("cleric", null, 1)], overrides: [new OverrideEntry(OverrideFields.Skill("perception"), 6)]);
        var withPassiveOverride = NewCharacter(Scores(wis: 14), [new ClassEntry("cleric", null, 1)], overrides: [new OverrideEntry(OverrideFields.PassivePerception, 20)]);

        Assert.Equal(16, Sheet(withSkillOverride).PassivePerception);
        Assert.True(Sheet(withSkillOverride).Skills.Single(s => s.Index == "perception").Overridden);
        Assert.Equal(20, Sheet(withPassiveOverride).PassivePerception);
    }

    [Fact]
    public void Saving_throws_add_proficiency_only_when_proficient()
    {
        var character = NewCharacter(
            Scores(str: 16, con: 14),
            [new ClassEntry("barbarian", null, 5)],
            [new ProficiencyEntry(ProficiencyType.SavingThrow, "str", Source: ProficiencySource.Class), new ProficiencyEntry(ProficiencyType.SavingThrow, "con", Source: ProficiencySource.Class)]);

        var sheet = Sheet(character);

        Assert.Equal(new SavingThrowValue(6, true, false), sheet.SavingThrows["str"]);
        Assert.Equal(new SavingThrowValue(5, true, false), sheet.SavingThrows["con"]);
        Assert.Equal(new SavingThrowValue(0, false, false), sheet.SavingThrows["dex"]);
        Assert.Equal(Abilities.All, sheet.SavingThrows.Keys);
    }
}
