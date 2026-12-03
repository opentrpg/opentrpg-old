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

public partial class CombatCalculatorTests
{
    [Theory]
    [InlineData(1, "1d4+3")]
    [InlineData(5, "1d6+3")]
    [InlineData(11, "1d8+3")]
    [InlineData(17, "1d10+3")]
    public void Monk_unarmed_strike_uses_martial_arts_and_Dex(int level, string damage)
    {
        var character = NewCharacter(Scores(str: 10, dex: 16), [new ClassEntry("monk", null, level)]);
        var sheet = Sheet(character);

        var unarmed = Assert.Single(CombatCalculator.Attacks(character, sheet, []));

        Assert.Equal((3 + sheet.ProficiencyBonus, damage), (unarmed.AttackBonus, unarmed.Damage));
    }

    [Fact]
    public void Monk_weapon_uses_Dex_and_the_martial_arts_die_when_larger()
    {
        var character = NewCharacter(Scores(str: 10, dex: 16), [new ClassEntry("monk", null, 11)], [WeaponProficiency("simple-weapons")]);

        var staff = Attacks(character, Quarterstaff)[0];

        Assert.Equal((3 + 4, "1d8+3", "1d8+3"), (staff.AttackBonus, staff.Damage, staff.VersatileDamage));
    }

    [Fact]
    public void Conditional_damage_follows_the_grip_and_the_other_weapons()
    {
        var character = NewCharacter(Scores(str: 16), [new ClassEntry("fighter", null, 1)], [WeaponProficiency("martial-weapons"), WeaponProficiency("simple-weapons")]);
        var sheet = WithModifiers(character,
            ("""{"all":[{"attackWith":"Weapon"},{"attackRange":"Melee"},{"grip":"OneHanded"},{"otherWeapon":false}]}""", 2),
            ("""{"all":[{"attackRange":"Melee"},{"grip":"TwoHanded"}]}""", 1));
        IReadOnlyList<AttackValue> With(params ItemTemplate[] weapons) =>
            CombatCalculator.Attacks(character, sheet, weapons.Select(t => new EquippedWeapon(Guid.NewGuid(), t.Index, TestItems.Effective(t))));

        var alone = With(TestItems.Longsword);
        var paired = With(TestItems.Longsword, Handaxe);

        Assert.Equal(("1d8+5", "1d10+4", "1+3"), (alone[0].Damage, alone[0].VersatileDamage, alone[1].Damage));
        Assert.Equal("with a weapon, in melee, wielded in one hand and with no other weapon",
            Assert.Single(alone[0].DamageBreakdown.Parts, p => p.Value == 2).Condition);
        Assert.Equal(("1d8+3", "1d6+3"), (paired[0].Damage, paired[1].Damage));
    }

    [Fact]
    public void State_modifiers_check_their_condition_on_every_attack_line()
    {
        var character = NewCharacter(Scores(str: 16, dex: 14), [new ClassEntry("fighter", null, 1)], [WeaponProficiency("simple-weapons")]);
        var raging = ConditionParser.FromJson("""{"all":[{"attackRange":"Melee"},{"attackAbility":"str"}]}""");
        var state = new StateAttackModifier(PanelStateModifier.DamageBonus, 2, raging, "Furia");

        var attacks = CombatCalculator.Attacks(character, Sheet(character),
            [new EquippedWeapon(null, "shortbow", TestItems.Effective(Shortbow)), new EquippedWeapon(null, "handaxe", TestItems.Effective(Handaxe))], [state]);

        Assert.Equal(("1d6+2", "1d6+5", "1+5"), (attacks[0].Damage, attacks[1].Damage, attacks[2].Damage));
        Assert.Equal("in melee and using Strength", attacks[2].DamageBreakdown.Parts[^1].Condition);
    }

    private static CharacterSheet WithModifiers(Dnd5eCharacter character, params (string Condition, int Value)[] damage) =>
        SheetCalculator.Calculate(new SheetInput(character, Classes, null, null, Skills, null, ChoiceEffects.None with
        {
            Modifiers = [.. damage.Select(d => new FeatureModifier("Estilo", ItemModifierKind.DamageBonus, null, d.Value, ConditionParser.FromJson(d.Condition)))],
        }));

    [Theory]
    [InlineData("1d8", 3, "1d8+3")]
    [InlineData("1d8", 0, "1d8")]
    [InlineData("1d8", -1, "1d8-1")]
    [InlineData("2d6", 4, "2d6+4")]
    public void Damage_format(string dice, int bonus, string expected) =>
        Assert.Equal(expected, CombatCalculator.FormatDamage(dice, bonus));
}
