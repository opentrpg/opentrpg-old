using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Tests.Items;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class LevelChoiceTests
{
    private static readonly OptionDefinition Defense = Option(
        "fighting-style-defense", "Defense", """[{"kind":"ArmorClassBonus","target":null,"value":1,"condition":{"not":{"armor":"None"}}}]""");

    private static readonly OptionDefinition Archery = Option(
        "fighting-style-archery", "Archery", """[{"kind":"AttackBonus","target":null,"value":2,"condition":{"all":[{"attackWith":"Weapon"},{"attackRange":"Ranged"}]}}]""");

    private static readonly OptionDefinition Dueling = Option(
        "fighting-style-dueling", "Dueling", """[{"kind":"DamageBonus","target":null,"value":2,"condition":{"all":[{"attackWith":"Weapon"},{"attackRange":"Melee"},{"grip":"OneHanded"},{"otherWeapon":false}]}}]""");

    private static readonly OptionDefinition Resilient = new()
    {
        Index = "pack-resilient",
        SetId = OptionSets.Feats,
        Name = "Resilient",
        AbilityIncreaseJson = """{"amount":1,"from":[]}""",
    };

    private static readonly OptionDefinition DreadfulWord = new()
    {
        Index = "eldritch-invocation-dreadful-word",
        SetId = "eldritch-invocations",
        Name = "Dreadful Word",
        ResourceJson = """{"key":"dreadful-word","name":"Dreadful Word","max":1,"recharge":"LongRest"}""",
    };

    private static readonly ItemTemplate Shortbow = ItemTemplate.CreateCatalog(Dnd5eCatalogSources.Srd, "shortbow", new Dnd5eItemData
    {
        Name = "Shortbow",
        Category = ItemCategory.Weapon,
        Subcategory = "Simple Ranged",
        DamageDice = "1d6",
        DamageType = "Piercing",
        Properties = ["ammunition", "range", "two-handed"],
        RangeNormal = 80,
        RangeLong = 320,
    }.ToTemplateData(), Now);

    private static readonly ItemTemplate Dagger = ItemTemplate.CreateCatalog(Dnd5eCatalogSources.Srd, "dagger", new Dnd5eItemData
    {
        Name = "Dagger",
        Category = ItemCategory.Weapon,
        Subcategory = "Simple Melee",
        DamageDice = "1d4",
        DamageType = "Piercing",
        Properties = ["finesse", "light", "thrown"],
    }.ToTemplateData(), Now);

    [Fact]
    public void Defense_adds_1_to_the_armor_class_only_while_wearing_armor()
    {
        var character = Fighter(Scores(dex: 14));
        Pick(character, "fighting-style", "OptionSet", "fighting-styles", Defense, level: 1);

        var armored = SheetWith(character, EquippedGear.FromEquipped([TestItems.Effective(TestItems.ChainMail)]));
        var unarmored = SheetWith(character, EquippedGear.None);

        Assert.Equal(17, armored.ArmorClass);
        Assert.Equal("17 = armor:Chain Mail 16, feature:Defense (level 1) 1", ItemModifierTests.Text(armored.Breakdowns["armorClass"]));
        Assert.Equal(12, unarmored.ArmorClass);
        Assert.DoesNotContain(unarmored.Breakdowns["armorClass"].Parts, p => p.Source == BreakdownSources.Feature);
    }

    [Fact]
    public void Ability_score_improvements_are_breakdown_parts_capped_at_20()
    {
        var character = Fighter(Scores(str: 19, dex: 14));
        character.RecordChoice(4, "fighter", "asi", new ChoiceSelection { Kind = "AsiOrFeat", Name = "ASI", Asi = new Dictionary<string, int> { ["str"] = 2 } }, Now);
        character.RecordChoice(8, "fighter", "asi", new ChoiceSelection { Kind = "AsiOrFeat", Name = "ASI", Asi = new Dictionary<string, int> { ["dex"] = 1, ["con"] = 1 } }, Now);

        var sheet = SheetWith(character, EquippedGear.None);

        Assert.Equal(20, sheet.Abilities["str"].Score);
        Assert.Equal(
            "20 = base:Base score 19, feature:Ability Score Improvement (level 4) 2, feature:Improvement limit (20) -1",
            ItemModifierTests.Text(sheet.Breakdowns["ability.str"]));
        Assert.Equal("15 = base:Base score 14, feature:Ability Score Improvement (level 8) 1", ItemModifierTests.Text(sheet.Breakdowns["ability.dex"]));
        Assert.Equal(11, sheet.Abilities["con"].Score);
    }

    [Fact]
    public void Rolled_hit_points_replace_the_average_of_their_level()
    {
        var character = NewCharacter(Scores(con: 14), [new ClassEntry("fighter", null, 3)]);
        character.RecordChoice(2, "fighter", CharacterChoice.HitPointsKey, new ChoiceSelection { Kind = ChoiceSelection.HitPointsKind, Roll = 3 }, Now);

        var sheet = Sheet(character);

        Assert.Equal(25, sheet.HitPointsMax);
        Assert.Equal("25 = class:Fighter 3 (d10; rolls 3) 19, ability:Constitution 6", ItemModifierTests.Text(sheet.Breakdowns["hitPointsMax"]));
    }

    [Fact]
    public void Option_resources_become_automatic_resources()
    {
        var character = NewCharacter(Scores(cha: 16), [new ClassEntry("warlock", null, 7)]);
        Pick(character, "eldritch-invocations", "OptionSet", "eldritch-invocations", DreadfulWord, level: 7);

        var sheet = SheetWith(character, EquippedGear.None, DreadfulWord);
        character.SyncAutoResources([.. SrdFeatures.Resources(character), .. sheet.ChoiceResources]);

        var resource = Assert.Single(character.Resources, r => r.Key == "dreadful-word");
        Assert.Equal((1, RechargeKind.LongRest, true), (resource.Max, resource.Recharge, resource.IsAuto));
    }

    private static OptionDefinition Option(string index, string name, string modifiers) =>
        new() { Index = index, SetId = OptionSets.FightingStyles, Name = name, ModifiersJson = modifiers };

    private static Dnd5eCharacter Fighter(AbilityScores scores) => NewCharacter(scores, [new ClassEntry("fighter", null, 1)]);

    private static void Pick(Dnd5eCharacter character, string key, string kind, string setId, OptionDefinition option, int level)
    {
        var classIndex = character.OrderedClasses[0].ClassIndex;
        character.RecordChoice(level, classIndex, key, new ChoiceSelection
        {
            Kind = kind,
            Name = key,
            SetId = setId,
            Selected = [new ChoiceItem(option.Index, option.Name)],
        }, Now);
    }

    private static CharacterSheet SheetWith(Dnd5eCharacter character, EquippedGear gear, params OptionDefinition[] extra)
    {
        var options = new[] { Defense, Archery, Dueling }.Concat(extra).DistinctBy(o => o.Index).ToDictionary(o => o.Index);
        var effects = ChoiceEffects.Build(character, i => options.GetValueOrDefault(i));
        return SheetCalculator.Calculate(new SheetInput(character, Classes, null, null, Skills, gear, effects));
    }

    private static IReadOnlyList<AttackValue> AttacksWith(Dnd5eCharacter character, OptionDefinition[] options, params ItemTemplate[] weapons)
    {
        var sheet = SheetWith(character, EquippedGear.None, options);
        return CombatCalculator.Attacks(character, sheet, weapons.Select(w => new EquippedWeapon(Guid.NewGuid(), w.Index, TestItems.Effective(w))));
    }
}
