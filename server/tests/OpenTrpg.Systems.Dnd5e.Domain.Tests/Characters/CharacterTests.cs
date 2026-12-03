using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class CharacterTests
{
    private readonly Guid _owner = Guid.NewGuid();
    private readonly Guid _other = Guid.NewGuid();

    [Fact]
    public void Create_starts_a_draft_with_default_scores()
    {
        var campaignId = Guid.NewGuid();

        var character = Dnd5eCharacter.Create(Character.Create(campaignId, _owner, "  Thorin  ", Now));

        Assert.Equal((campaignId, (Guid?)_owner, "Thorin", CharacterStatus.Draft, HpMode.Average, true), (character.CampaignId, character.OwnerUserId, character.Name, character.Status, character.HpMode, character.ApplyRacialBonuses));
        Assert.Equal(AbilityScores.Default, character.BaseAbilities);
        Assert.Equal(0, character.TotalLevel);
        Assert.Empty(character.Conditions);
        Assert.Empty(character.HitDiceUsed);
        Assert.Equal(Now, character.Character.UpdatedAt);
    }

    [Theory]
    [InlineData("")]
    [InlineData("  ")]
    public void Create_rejects_empty_names(string name) =>
        Assert.Throws<DomainException>(() => Character.Create(Guid.NewGuid(), null, name, Now));

    [Fact]
    public void ApplySheetEdit_changes_only_the_given_fields()
    {
        var character = NewCharacter(ownerUserId: _owner);
        character.ApplySheetEdit(new SheetEdit { RaceIndex = "dwarf", SubraceIndex = "hill-dwarf", Notes = "n", CopperPieces = 150 }, Now);

        var later = Now.AddHours(1);
        character.ApplySheetEdit(new SheetEdit { Alignment = "Lawful Good", BaseAbilities = Scores(str: 15) }, later);

        Assert.Equal(("dwarf", "hill-dwarf", "Lawful Good", "n", 150), (character.RaceIndex, character.SubraceIndex, character.Alignment, character.Character.Notes, character.Character.Money));
        Assert.Equal(15, character.BaseStr);
        Assert.Equal(later, character.Character.UpdatedAt);
    }

    [Fact]
    public void Changing_the_race_clears_the_subrace_and_empty_string_clears_values()
    {
        var character = NewCharacter();
        character.ApplySheetEdit(new SheetEdit { RaceIndex = "dwarf", SubraceIndex = "hill-dwarf", BackgroundIndex = "acolyte" }, Now);

        character.ApplySheetEdit(new SheetEdit { RaceIndex = "elf", BackgroundIndex = "" }, Now);

        Assert.Equal("elf", character.RaceIndex);
        Assert.Null(character.SubraceIndex);
        Assert.Null(character.BackgroundIndex);
        Assert.Throws<DomainException>(() => character.ApplySheetEdit(new SheetEdit { RaceIndex = "", SubraceIndex = "high-elf" }, Now));
    }

    [Fact]
    public void Invalid_sheet_edits_change_nothing()
    {
        var character = NewCharacter(classes: [new ClassEntry("fighter", null, 1)]);

        Assert.Throws<DomainException>(() => character.ApplySheetEdit(
            new SheetEdit { Name = "Nuevo", Classes = [new ClassEntry("fighter", null, 21)] },
            Now));

        Assert.Equal("Test", character.Name);
        Assert.Equal(1, character.TotalLevel);
    }

    [Theory]
    [MemberData(nameof(InvalidClassLists))]
    public void ReplaceClasses_validates_levels_and_duplicates(ClassEntry[] classes)
    {
        var character = NewCharacter();

        var error = Assert.Throws<DomainException>(() => character.ReplaceClasses(classes, Now));
        Assert.Equal(DomainErrorKind.RuleViolation, error.Kind);
    }

    public static TheoryData<ClassEntry[]> InvalidClassLists() => new()
    {
        new[] { new ClassEntry("fighter", null, 0) },
        new[] { new ClassEntry("fighter", null, 12), new ClassEntry("wizard", null, 9) },
        new[] { new ClassEntry("fighter", null, 1), new ClassEntry("fighter", null, 2) },
        new[] { new ClassEntry(" ", null, 1) },
    };

    [Fact]
    public void ReplaceClasses_keeps_ids_sets_order_and_trims_spent_hit_dice()
    {
        var character = NewCharacter(classes: [new ClassEntry("fighter", null, 4), new ClassEntry("wizard", null, 2)]);
        var fighter = character.Classes.Single(c => c.ClassIndex == "fighter");
        character.ShortRest(new Dictionary<string, int> { ["fighter"] = 4, ["wizard"] = 1 }, Sheet(character), new FixedDice(1), Now);

        character.ReplaceClasses([new ClassEntry("rogue", null, 1), new ClassEntry("fighter", "champion", 2)], Now);

        Assert.Equal(["rogue", "fighter"], character.OrderedClasses.Select(c => c.ClassIndex));
        Assert.Same(fighter, character.Classes.Single(c => c.ClassIndex == "fighter"));
        Assert.Equal(("champion", 2, 1), (fighter.SubclassIndex, fighter.Level, fighter.Order));
        Assert.Equal(new Dictionary<string, int> { ["fighter"] = 2 }, character.HitDiceUsed);
    }

    [Fact]
    public void Proficiencies_reject_duplicates_and_expertise_outside_skills_and_tools()
    {
        var character = NewCharacter();

        Assert.Throws<DomainException>(() => character.ReplaceProficiencies([new ProficiencyEntry(ProficiencyType.Armor, "Light Armor", Expertise: true)], Now));
        Assert.Throws<DomainException>(() => character.ReplaceProficiencies([new ProficiencyEntry(ProficiencyType.Skill, "stealth"), new ProficiencyEntry(ProficiencyType.Skill, "stealth", true)], Now));

        character.ReplaceProficiencies([new ProficiencyEntry(ProficiencyType.Tool, "Thieves' Tools", true), new ProficiencyEntry(ProficiencyType.Language, "Common")], Now);
        Assert.Equal(2, character.Proficiencies.Count);
    }

    [Fact]
    public void Spells_are_unique_per_class_and_always_prepared_implies_prepared()
    {
        var character = NewCharacter();

        character.ReplaceSpells([new SpellEntry("bless", "cleric", false, AlwaysPrepared: true), new SpellEntry("bless", "paladin", false)], Now);

        Assert.True(character.Spells.Single(s => s.ClassIndex == "cleric").IsPrepared);
        Assert.Throws<DomainException>(() => character.ReplaceSpells([new SpellEntry("bless", "cleric", true), new SpellEntry("bless", "cleric", false)], Now));
    }

}
