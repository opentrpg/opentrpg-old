using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class SheetRulesTests
{
    private static readonly SheetVariables Context = TestVariables.Level(7, 3, a => a == "wis" ? 2 : 0) with { OwnerLevel = 5, WalkingSpeed = 25 };

    [Fact]
    public void Formula_parts_say_where_each_point_comes_from()
    {
        var parts = ModifierFormulas.Parts("level + 2*mod:wis + 1", ItemModifierKind.HitPointsMaxBonus, "Robusto (level 4)", Context)!;

        Assert.Equal(
            [("Robusto (level 4): character level", 7), ("Robusto (level 4): 2 × Wisdom", 4), ("Robusto (level 4)", 1)],
            parts.Select(p => (p.Label, p.Value)).ToList());
        Assert.All(parts, p => Assert.Equal(BreakdownSources.Feature, p.Source));
        Assert.Equal(25, ModifierFormulas.Parts("speed:walk", ItemModifierKind.Speed, "Aletas", Context)!.Sum(p => p.Value));
        Assert.Equal(6, ModifierFormulas.Parts("level/2 + prof", ItemModifierKind.HitPointsMaxBonus, "Aletas", Context)!.Sum(p => p.Value));
    }

    [Theory]
    [InlineData("level", ItemModifierKind.HitPointsMaxBonus, true)]
    [InlineData("level/2 + prof + classLevel", ItemModifierKind.HitPointsMaxBonus, true)]
    [InlineData("characterLevel", ItemModifierKind.HitPointsMaxBonus, false)]
    [InlineData("halfCharacterLevel + proficiencyBonus", ItemModifierKind.HitPointsMaxBonus, false)]
    [InlineData("speed:walk", ItemModifierKind.HitPointsMaxBonus, false)]
    [InlineData("speed:walk", ItemModifierKind.Speed, true)]
    [InlineData("walk", ItemModifierKind.Speed, false)]
    [InlineData("1d6", ItemModifierKind.DamageBonus, false)]
    [InlineData("spellDc", ItemModifierKind.HitPointsMaxBonus, false)]
    public void Formulas_follow_the_grammar(string formula, ItemModifierKind kind, bool valid) =>
        Assert.Equal(valid, ModifierFormulas.Parse(formula, kind) is not null);

    [Fact]
    public void A_long_rest_can_recover_every_hit_die()
    {
        var character = ActiveCharacter([new ClassEntry("fighter", null, 4)], out var sheet);
        character.ShortRest(new Dictionary<string, int> { ["fighter"] = 4 }, sheet, new FixedDice(1), Now);

        character.LongRest(sheet.HitPointsMax, Now, allHitDice: true);

        Assert.Equal(4, character.HitDiceRemaining("fighter"));
    }

    [Fact]
    public void The_death_save_threshold_limits_the_failures()
    {
        var character = ActiveCharacter([new ClassEntry("fighter", null, 1)], out var sheet);

        Assert.Throws<DomainException>(() => { character.ApplyCombatUpdate(new CombatUpdate { DeathSaveFailures = 4 }, sheet.HitPointsMax, Now); });
        character.ApplyCombatUpdate(new CombatUpdate { DeathSaveFailures = 4 }, sheet.HitPointsMax, Now, deathSaveFailuresToDie: 4);

        Assert.Equal(4, character.DeathSaveFailures);
    }

    [Fact]
    public void Weapon_rules_are_read_from_the_system_data()
    {
        const string json = """
            {"addAbilityToDamage":true,"requires":{"str":15,"luck":3},"attunementClasses":["vigia-ejemplo"],
             "firearm":{"misfire":2,"era":"renaissance"}}
            """;

        var rules = WeaponRules.Parse(json);

        Assert.True(rules.AddAbilityToDamage);
        Assert.Equal(new Dictionary<string, int> { ["str"] = 15 }, rules.Requires);
        Assert.Equal(["vigia-ejemplo"], rules.AttunementClasses);
        Assert.Equal("renaissance", rules.FirearmEra);
        Assert.Equal(["Requires Fuerza 15; you have 12."], rules.UnmetRequirements(_ => 12, _ => "Fuerza").ToList());
        Assert.Same(WeaponRules.None, WeaponRules.Parse("not json"));
    }

    [Fact]
    public void Item_modes_are_read_from_the_system_data_with_their_own_weapon_rules()
    {
        const string json = """
            {"modes":[{"key":"filo","name":"Filo","weapon":{"damage":{"dice":"1d8"}}},
              {"key":"maza","name":"Maza","proficiencyAs":"warhammer","modifiers":[{"kind":"AttackBonus","value":1}],
               "weapon":{"damage":{"dice":"1d12"},"requires":{"str":16},"addAbilityToDamage":false}},{"name":"Sin clave"}],
             "defaultMode":"maza","switchCost":"Custom","switchText":"Gira el mango."}
            """;

        var set = ItemModeSet.Of(System.Text.Json.Nodes.JsonNode.Parse(json)!.AsObject())!;

        Assert.Equal(["filo", "maza"], set.Modes.Select(m => m.Key));
        Assert.Equal((SwitchCost.Custom, "Gira el mango."), (set.SwitchCost, set.SwitchText));
        Assert.Equal("maza", set.Active(null).Key);
        Assert.Equal("filo", set.Active("filo").Key);
        Assert.Equal(("warhammer", 1), (set.Modes[1].ProficiencyAs, set.Modes[1].Modifiers.Single().Value));
        Assert.Equal((16, false), (set.Modes[1].Rules.Requires["str"], set.Modes[1].Rules.AddAbilityToDamage));
        Assert.Empty(set.Modes[0].Rules.Requires);
        Assert.Null(ItemModeSet.Of(System.Text.Json.Nodes.JsonNode.Parse("""{"modes":[{"key":"x"}]}""")!.AsObject()));
    }

    [Fact]
    public void Grants_parse_defenses_size_saves_and_natural_weapons()
    {
        const string json = """
            {"resistances":["fire"],"immunities":["poison"],"conditionImmunities":["charmed"],"size":"Small",
             "removeSavingThrows":{"choose":1,"from":["str"]},"skillChoicesDelta":-1,
             "naturalWeapons":[{"name":"Garras","damage":"1d4","damageByLevel":{"5":"1d6","11":"1d8"},"damageType":"slashing","finesse":true}]}
            """;

        var grants = LevelChoiceJson.ParseGrants(json);

        Assert.Equal(["fire"], grants.Resistances);
        Assert.Equal(["poison"], grants.Immunities);
        Assert.Equal(["charmed"], grants.ConditionImmunities);
        Assert.Equal(("small", -1), (grants.Size, grants.SkillChoicesDelta));
        Assert.Equal(["str"], grants.RemoveSavingThrows!.Fixed);
        Assert.Empty(new RemovedSavingThrows(1, ["str", "con"]).Fixed);
        var claws = Assert.Single(grants.NaturalWeapons);
        Assert.Equal(("1d4", "1d6", "1d8"), (claws.DamageAt(TestVariables.Level(1)), claws.DamageAt(TestVariables.Level(7)), claws.DamageAt(TestVariables.Level(20))));
        Assert.True(grants.HasSheetEffects);
    }

    [Fact]
    public void An_ability_maximum_feature_caps_the_score_at_its_value_instead_of_20()
    {
        var hardy = new FeatureDefinition
        {
            Index = "pack-hardy",
            Name = "Robustez de ejemplo",
            ClassIndex = "fighter",
            Level = 1,
            ModifiersJson = """[{"kind":"AbilityMax","target":"con","value":22}]""",
        };
        var character = NewCharacter(Scores(con: 24), [new ClassEntry("fighter", null, 1)]);

        var plain = SheetCalculator.Calculate(new SheetInput(character, Classes, null, null, Skills, EquippedGear.None, ChoiceEffects.None));
        var capped = SheetCalculator.Calculate(new SheetInput(character, Classes, null, null, Skills, EquippedGear.None, ChoiceEffects.None with
        {
            Modifiers = ChoiceEffects.FeatureModifiers(character, [hardy]),
        }));

        Assert.Equal(20, plain.AbilityMaxScores["con"]);
        Assert.Equal(22, capped.AbilityMaxScores["con"]);
        Assert.True(capped.Abilities["con"].Score <= 22);
        Assert.Equal(20, capped.AbilityMaxScores["str"]);
    }

    private static Dnd5eCharacter ActiveCharacter(IReadOnlyList<ClassEntry> classes, out CharacterSheet sheet)
    {
        var character = NewCharacter(Scores(con: 12), classes);
        sheet = Sheet(character);
        character.Activate(sheet.HitPointsMax, Now);
        return character;
    }
}
