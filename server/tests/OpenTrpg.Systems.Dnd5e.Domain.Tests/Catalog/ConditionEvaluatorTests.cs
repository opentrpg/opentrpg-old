using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Catalog;

public class ConditionEvaluatorTests
{
    private static readonly ConditionContext Unarmored = new() { Sheet = new ConditionSheetFacts() };

    private static readonly ConditionContext InLeather = new()
    {
        Sheet = new ConditionSheetFacts
        {
            Armor = ArmorWeight.Light,
            ArmorIndex = "leather-armor",
            Shield = true,
            States = new HashSet<string> { "furia-ejemplo" },
            Conditions = new HashSet<string> { "poisoned" },
            Resources = new Dictionary<string, int> { ["ki"] = 3 },
        },
    };

    private static readonly ConditionAttackFacts Longsword = new(AttackRange.Melee, AttackWith.Weapon)
    {
        Properties = new HashSet<string> { "versatile" },
        Category = WeaponCategory.Martial,
        Grip = WeaponGrip.OneHanded,
        Ability = "str",
    };

    [Theory]
    [InlineData("""{"armor":"None"}""", true, false)]
    [InlineData("""{"not":{"armor":"None"}}""", false, true)]
    [InlineData("""{"armor":["None","Light"]}""", true, true)]
    [InlineData("""{"armor":["Medium","Heavy"]}""", false, false)]
    [InlineData("""{"armor":"leather-armor"}""", false, true)]
    [InlineData("""{"all":[{"armor":"None"},{"shield":false}]}""", true, false)]
    [InlineData("""{"shield":true}""", false, true)]
    [InlineData("""{"state":"furia-ejemplo"}""", false, true)]
    [InlineData("""{"hasCondition":"poisoned"}""", false, true)]
    [InlineData("""{"resource":{"key":"ki","min":2}}""", false, true)]
    [InlineData("""{"resource":{"key":"ki","max":2}}""", false, false)]
    [InlineData("""{"any":[{"state":"furia-ejemplo"},{"armor":"None"}]}""", true, true)]
    public void Sheet_atoms_read_the_gear_states_conditions_and_resources(string json, bool unarmored, bool inLeather)
    {
        var condition = ConditionParser.FromJson(json);

        Assert.Equal((unarmored, inLeather), (ConditionEvaluator.Holds(condition, Unarmored), ConditionEvaluator.Holds(condition, InLeather)));
    }

    [Theory]
    [InlineData("""{"attackRange":"Melee"}""", true)]
    [InlineData("""{"attackWith":"Weapon"}""", true)]
    [InlineData("""{"weaponCategory":"Martial"}""", true)]
    [InlineData("""{"weaponProperty":"versatile"}""", true)]
    [InlineData("""{"weaponProperty":"firearm"}""", false)]
    [InlineData("""{"all":[{"attackWith":"Weapon"},{"attackRange":"Melee"},{"grip":"OneHanded"},{"otherWeapon":false}]}""", true)]
    [InlineData("""{"all":[{"attackRange":"Melee"},{"attackAbility":"str"}]}""", true)]
    [InlineData("""{"offHand":true}""", false)]
    [InlineData("""{"cantrip":true}""", false)]
    public void Attack_atoms_need_an_attack_line(string json, bool onTheSword)
    {
        var condition = ConditionParser.FromJson(json);

        Assert.Equal(onTheSword, ConditionEvaluator.Holds(condition, Unarmored.WithAttack(Longsword)));
        Assert.False(ConditionEvaluator.Holds(condition, Unarmored));
    }

    [Fact]
    public void No_condition_always_holds_and_a_versatile_grip_is_two_handed()
    {
        var twoHanded = ConditionParser.FromJson("""{"all":[{"attackRange":"Melee"},{"grip":"TwoHanded"}]}""");

        Assert.True(ConditionEvaluator.Holds(null, null));
        Assert.False(ConditionEvaluator.Holds(twoHanded, Unarmored.WithAttack(Longsword)));
        Assert.True(ConditionEvaluator.Holds(twoHanded, Unarmored.WithAttack(Longsword with { Grip = WeaponGrip.TwoHanded })));
    }

    [Fact]
    public void Sheet_facts_come_from_the_character_and_the_equipped_armor()
    {
        var character = Characters.TestCatalog.NewCharacter(Characters.TestCatalog.Scores());
        var gear = EquippedGear.FromEquipped([TestItems.Effective(TestItems.ChainMail), TestItems.Effective(TestItems.Shield)]);

        var facts = ConditionSheetFacts.Of(character, gear with { ArmorIndex = "chain-mail" });

        Assert.Equal((ArmorWeight.Heavy, "chain-mail", true), (facts.Armor, facts.ArmorIndex, facts.Shield));
        Assert.Equal(ArmorWeight.None, ConditionSheetFacts.Of(character, EquippedGear.None).Armor);
    }

    [Theory]
    [InlineData("""{"not":{"armor":"None"}}""", "while wearing armor")]
    [InlineData("""{"armor":"None"}""", "while wearing no armor")]
    [InlineData("""{"all":[{"armor":"None"},{"shield":false}]}""", "while wearing no armor and without a shield")]
    [InlineData("""{"armor":["None","Light"]}""", "while wearing no armor or light armor")]
    [InlineData("""{"all":[{"attackWith":"Weapon"},{"attackRange":"Ranged"}]}""", "with a weapon and at range")]
    [InlineData("""{"any":[{"cantrip":true},{"not":{"all":[{"shield":true},{"state":"furia-ejemplo"}]}}]}""",
        "with cantrips or not (with a shield and while furia-ejemplo is active)")]
    public void Conditions_describe_themselves(string json, string text) =>
        Assert.Equal(text, ConditionText.Describe(ConditionParser.FromJson(json)));
}
