using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Tests.Items;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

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

    [Theory]
    [InlineData("1d8", 3, "1d8+3")]
    [InlineData("1d8", 0, "1d8")]
    [InlineData("1d8", -1, "1d8-1")]
    [InlineData("2d6", 4, "2d6+4")]
    public void Damage_format(string dice, int bonus, string expected) =>
        Assert.Equal(expected, CombatCalculator.FormatDamage(dice, bonus));

    [Theory]
    [InlineData(1, "2d8")]
    [InlineData(2, "3d8")]
    [InlineData(4, "5d8")]
    [InlineData(5, "5d8")]
    public void Divine_smite_dice(int slotLevel, string dice) => Assert.Equal(dice, CombatCalculator.DivineSmiteDice(slotLevel));
}
