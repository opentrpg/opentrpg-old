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
    public void Chosen_racial_ability_bonuses_go_to_the_race_breakdown_and_respect_apply_racial_bonuses()
    {
        var character = NewCharacter(Scores(dex: 14, con: 13, cha: 15), [new ClassEntry("rogue", null, 1)]);
        var halfElf = new RaceInfo(30, [new AbilityBonus("cha", 2)]) { Name = "Half-Elf" };
        character.RecordOriginChoice(
            "race.abilityBonuses",
            new ChoiceSelection { Kind = OriginChoiceKeys.AbilityBonusKind, Asi = new Dictionary<string, int> { ["dex"] = 1, ["con"] = 1 } },
            Now);

        var sheet = SheetWithChoices(character, halfElf);

        Assert.Equal((15, 14, 17), (sheet.Abilities["dex"].Score, sheet.Abilities["con"].Score, sheet.Abilities["cha"].Score));
        Assert.Contains(sheet.Breakdowns["ability.dex"].Parts, p => p is { Source: BreakdownSources.Race, Label: "Race (choice)", Value: 1 });
        Assert.DoesNotContain(character.Choices, c => !c.IsOrigin);

        character.ApplySheetEdit(new SheetEdit { ApplyRacialBonuses = false }, Now);
        Assert.Equal(14, SheetWithChoices(character, halfElf).Abilities["dex"].Score);
    }

    [Fact]
    public void Origin_skills_become_race_proficiencies_survive_full_edits_and_go_away_with_the_race()
    {
        var character = NewCharacter(classes: [new ClassEntry("rogue", null, 1)]);
        character.ApplySheetEdit(new SheetEdit { RaceIndex = "half-elf" }, Now);
        character.RecordOriginChoice(
            "race.skills",
            new ChoiceSelection { Kind = OriginChoiceKeys.SkillKind, Selected = [new ChoiceItem("stealth", "Stealth"), new ChoiceItem("perception", "Perception")] },
            Now);

        Assert.Equal(ProficiencySource.Race, character.FindProficiency(ProficiencyType.Skill, "stealth")!.Source);

        character.ApplySheetEdit(new SheetEdit { Proficiencies = [new ProficiencyEntry(ProficiencyType.Skill, "acrobatics")] }, Now);
        Assert.NotNull(character.FindProficiency(ProficiencyType.Skill, "perception"));

        character.RecordOriginChoice(
            "race.skills",
            new ChoiceSelection { Kind = OriginChoiceKeys.SkillKind, Selected = [new ChoiceItem("stealth", "Stealth"), new ChoiceItem("athletics", "Athletics")] },
            Now);
        Assert.Null(character.FindProficiency(ProficiencyType.Skill, "perception"));
        Assert.Single(character.OriginChoices);

        character.ApplySheetEdit(new SheetEdit { RaceIndex = "human" }, Now);
        Assert.Empty(character.OriginChoices);
        Assert.Null(character.FindProficiency(ProficiencyType.Skill, "stealth"));
        Assert.NotNull(character.FindProficiency(ProficiencyType.Skill, "acrobatics"));
        Assert.Throws<DomainException>(() => character.RecordOriginChoice("skills", new ChoiceSelection(), Now));
    }

    [Fact]
    public void A_dragonborn_ancestry_gives_its_resistance_and_breath_weapon()
    {
        var character = NewCharacter(Scores(con: 14), [new ClassEntry("fighter", null, 6)]);
        var red = new TraitOption("draconic-ancestry-red", "Draconic Ancestry (Red)", [])
        {
            DamageType = "fire",
            BreathWeapon = new BreathWeaponInfo("Breath Weapon", "15 ft. cone", "dex", new Dictionary<int, string> { [1] = "2d6", [6] = "3d6", [11] = "4d6" }),
        };
        var dragonborn = new RaceInfo(30, [new AbilityBonus("str", 2)])
        {
            Name = "Dragonborn",
            Choices = new RaceChoices { TraitOptions = [new TraitOptionChoice("draconic-ancestry", "Draconic Ancestry", 1, [red])] },
        };
        Assert.Empty(SheetWithChoices(character, dragonborn).Resistances);

        character.RecordOriginChoice(
            "race.trait.draconic-ancestry",
            new ChoiceSelection { Kind = OriginChoiceKeys.TraitOptionKind, Selected = [new ChoiceItem(red.Index, red.Name)] },
            Now);
        var sheet = SheetWithChoices(character, dragonborn);

        Assert.Equal(new ResistanceValue("fire", BreakdownSources.Race, "Draconic Ancestry (Red)"), Assert.Single(sheet.Resistances));
        Assert.Equal(new BreathWeaponValue("Breath Weapon", BreakdownSources.Race, "fire", "3d6", "dex", "15 ft. cone", 8 + 2 + 3), sheet.BreathWeapon);
        Assert.Equal(sheet.BreathWeapon!.Dc, sheet.Breakdowns[SheetCalculator.BreathWeaponDcKey].Total);
    }

    [Fact]
    public void Race_resistances_are_listed_with_their_race()
    {
        var sheet = Sheet(NewCharacter(), Dwarf with { Name = "Dwarf", Resistances = ["poison"] });

        Assert.Equal(new ResistanceValue("poison", BreakdownSources.Race, "Dwarf"), Assert.Single(sheet.Resistances));
    }

    [Fact]
    public void Race_choices_round_trip_through_json()
    {
        var choices = new RaceChoices
        {
            AbilityBonuses = new AbilityBonusChoice(2, 1, [new OriginOption("str", "STR"), new OriginOption("dex", "DEX")]),
            Languages = [new GrantGroup("base", [new OriginOption("Elvish", "Elvish")], 1, []) { Label = "Lengua" }],
            Tools = [new GrantGroup("juego", [], 1, []) { FromCategory = new ItemCategoryFilter("Tool", "Gaming Sets") }],
            Cantrip = new CantripChoice(1, "wizard", [new OriginOption("light", "Light")]),
            TraitOptions = [new TraitOptionChoice("ancestry", "Ancestry", 1, [new TraitOption("a", "A", ["x"]) { DamageType = "cold" }])],
        };

        var parsed = RaceChoices.Parse(choices.ToJson());

        Assert.Equal((2, 1, "dex"), (parsed.AbilityBonuses!.Choose, parsed.AbilityBonuses.Amount, parsed.AbilityBonuses.From[1].Index));
        Assert.Equal(("wizard", "cold"), (parsed.Cantrip!.SpellList, parsed.TraitOptions[0].Options[0].DamageType));
        Assert.Equal(("base", "Lengua", "Elvish", 1), (parsed.Languages[0].Key, parsed.Languages[0].Label, parsed.Languages[0].Fixed[0].Index, parsed.Languages[0].Choose));
        Assert.Equal("Gaming Sets", parsed.Tools[0].FromCategory!.Subcategory);
        Assert.Empty(parsed.Skills);
        Assert.Empty(parsed.Languages[0].From);
        Assert.Null(RaceChoices.None.ToJson());
        Assert.True(RaceChoices.Parse("not json").IsEmpty);
    }
}
