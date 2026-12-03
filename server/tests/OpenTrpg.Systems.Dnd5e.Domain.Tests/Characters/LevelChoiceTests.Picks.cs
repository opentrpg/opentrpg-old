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
    [Fact]
    public void Archery_adds_2_to_ranged_attacks_only()
    {
        var character = NewCharacter(Scores(str: 10, dex: 16), [new ClassEntry("fighter", null, 1)], [new ProficiencyEntry(ProficiencyType.Weapon, "simple-weapons")]);
        Pick(character, "fighting-style", "OptionSet", "fighting-styles", Archery, level: 1);

        var attacks = AttacksWith(character, [Archery], Shortbow, Dagger);

        var bow = attacks.Single(a => a.Name == "Shortbow");
        Assert.Equal(3 + 2 + 2, bow.AttackBonus);
        Assert.Contains(bow.AttackBreakdown.Parts, p => p is { Source: BreakdownSources.Feature, Label: "Archery (level 1)", Value: 2 });
        Assert.Equal(3 + 2, attacks.Single(a => a.Name == "Dagger").AttackBonus);
        Assert.Equal(0 + 2, attacks.Single(a => a.Name == CombatCalculator.UnarmedStrikeName).AttackBonus);
    }

    [Fact]
    public void Dueling_adds_2_damage_to_a_one_handed_weapon_alone_but_not_to_its_two_handed_grip()
    {
        var character = NewCharacter(Scores(str: 16), [new ClassEntry("fighter", null, 1)], [new ProficiencyEntry(ProficiencyType.Weapon, "martial-weapons")]);
        Pick(character, "fighting-style", "OptionSet", "fighting-styles", Dueling, level: 1);

        var alone = AttacksWith(character, [Dueling], TestItems.Longsword).Single(a => a.Name == "Longsword");
        var withDagger = AttacksWith(character, [Dueling], TestItems.Longsword, Dagger).Single(a => a.Name == "Longsword");

        Assert.Equal(("1d8+5", "1d10+3"), (alone.Damage, alone.VersatileDamage));
        Assert.Contains(alone.DamageBreakdown.Parts, p => p is { Source: BreakdownSources.Feature, Label: "Dueling (level 1)", Value: 2 });
        Assert.Equal("1d8+3", withDagger.Damage);
    }

    [Fact]
    public void Replaced_picks_are_no_longer_active()
    {
        var character = NewCharacter(Scores(cha: 16), [new ClassEntry("warlock", null, 3)]);
        character.RecordChoice(2, "warlock", "eldritch-invocations", new ChoiceSelection
        {
            Kind = "OptionSet",
            SetId = "eldritch-invocations",
            Selected = [new ChoiceItem("a", "A"), new ChoiceItem("b", "B")],
        }, Now);
        character.RecordChoice(3, "warlock", "eldritch-invocations", new ChoiceSelection
        {
            Kind = "OptionSet",
            SetId = "eldritch-invocations",
            Selected = [new ChoiceItem("c", "C")],
            Replaced = [new ChoiceItem("a", "A")],
        }, Now);

        Assert.Equal(["b", "c"], character.ActivePicks().Select(p => p.Item.Index).Order());
    }

    [Fact]
    public void Multiclassing_checks_the_new_class_and_the_current_ones()
    {
        static Func<string, int> Scores(int str = 10, int dex = 10, int @int = 10, int cha = 10) =>
            a => a switch { "str" => str, "dex" => dex, "int" => @int, "cha" => cha, _ => 10 };

        var rules = new Dictionary<string, ClassMulticlassing>
        {
            ["wizard"] = new(new Dictionary<string, int> { ["int"] = 13 }, [], [], [], 0),
            ["fighter"] = new(new Dictionary<string, int>(), [], [], [], 0)
            {
                AnyOf = [new Dictionary<string, int> { ["str"] = 13 }, new Dictionary<string, int> { ["dex"] = 13 }],
            },
            ["paladin"] = new(new Dictionary<string, int> { ["str"] = 13, ["cha"] = 13 }, [], [], [], 0),
        };
        string? WhyNot(string next, string[] current, Func<string, int> score) => MulticlassRules.WhyNot(next, current, score, rules.GetValueOrDefault);

        Assert.Equal("Wizard requires Intelligence 13.", WhyNot("wizard", ["fighter"], Scores(str: 16, @int: 12)));
        Assert.Null(WhyNot("wizard", ["fighter"], Scores(str: 16, @int: 13)));
        Assert.Null(WhyNot("fighter", ["wizard"], Scores(dex: 13, @int: 13)));
        Assert.Equal("To leave Wizard you need Intelligence 13.", WhyNot("fighter", ["wizard"], Scores(str: 13, @int: 12)));
        Assert.Equal("Fighter requires Strength 13 or Dexterity 13.", WhyNot("fighter", [], Scores()));
        Assert.Equal("Paladin requires Strength 13 and Charisma 13.", WhyNot("paladin", [], Scores()));
        rules["sample-tinkerer"] = new(new Dictionary<string, int> { ["int"] = 13 }, [], [], [], 0);
        Assert.Equal(
            "Tinkerer requires Intelligence 13.",
            MulticlassRules.WhyNot("sample-tinkerer", ["fighter"], Scores(str: 13), rules.GetValueOrDefault, i => i == "sample-tinkerer" ? "Tinkerer" : i));
    }

    [Fact]
    public void Level_up_needs_a_grant_for_players_but_not_for_dms()
    {
        var character = Fighter(Scores());

        Assert.Throws<DomainException>(() => character.LevelUpTarget(actorIsDm: false));
        Assert.Equal(2, character.LevelUpTarget(actorIsDm: true));

        character.GrantLevelUp(Guid.NewGuid(), Now);
        Assert.Equal(2, character.LevelUpTarget(actorIsDm: false));
        character.AdvanceClass("wizard", Now);

        Assert.Null(character.PendingLevelUpTo);
        Assert.Equal([("fighter", 1, 0), ("wizard", 1, 1)], character.OrderedClasses.Select(c => (c.ClassIndex, c.Level, c.Order)));
    }

    [Fact]
    public void Seed_json_is_parsed_tolerantly()
    {
        var option = new OptionDefinition
        {
            Index = "x",
            SetId = "s",
            Name = "X",
            PrerequisitesJson = """{"minLevel":5,"pactBoon":"pact-of-the-blade","cantrip":null,"abilities":{"STR":13}}""",
            ModifiersJson = """[{"kind":"Nope","value":1},{"kind":"SpeedBonus","value":10}]""",
            GrantsJson = """{"skills":["deception"],"spells":[{"index":"hold-person","minLevel":3},"bane"]}""",
            ResourceJson = """{"key":"k","name":"K","max":"prof","recharge":"ShortRest"}""",
        };

        Assert.Equal((5, "pact-of-the-blade", (string?)null, 13), (option.Prerequisites.MinLevel, option.Prerequisites.PactBoon, option.Prerequisites.Cantrip, option.Prerequisites.Abilities["str"]));
        Assert.Equal([new ChoiceModifier(ItemModifierKind.SpeedBonus, null, 10, null)], option.Modifiers);
        Assert.Equal([new GrantedSpell("hold-person", 3), new GrantedSpell("bane", null)], option.Grants.Spells);
        Assert.Equal(3, option.Resource!.Calculate(TestVariables.Level(5, 3))!.Total);
        Assert.Equal(RechargeKind.ShortRest, option.Resource.Recharge);
        Assert.Empty(new OptionDefinition { Index = "y", SetId = "s", Name = "Y", ModifiersJson = "not json" }.Modifiers);
    }
}
