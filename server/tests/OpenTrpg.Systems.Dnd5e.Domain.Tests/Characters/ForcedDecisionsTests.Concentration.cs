using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class ForcedDecisionsTests
{
    [Theory]
    [InlineData(30, 15)]
    [InlineData(8, 10)]
    [InlineData(21, 10)]
    [InlineData(23, 11)]
    public void Concentration_dc_is_half_the_damage_with_a_minimum_of_10(int damage, int dc)
    {
        var cleric = ActiveCleric(out _);
        cleric.SetConcentration("bless", Now);

        var result = cleric.ApplyDamage(damage, Now);

        Assert.Equal((dc, false), (result.ConcentrationCheckDc, result.ConcentrationEnded));
        Assert.Equal("bless", cleric.ConcentratingOnSpellIndex);
        Assert.Equal(dc, Dnd5eCharacter.ConcentrationCheckDc(damage));
    }

    [Fact]
    public void Damage_absorbed_by_temporary_hit_points_still_asks_for_the_save()
    {
        var cleric = ActiveCleric(out var sheet);
        cleric.ApplyCombatUpdate(new CombatUpdate { TemporaryHitPoints = 40 }, sheet.HitPointsMax, Now);
        cleric.SetConcentration("bless", Now);

        var result = cleric.ApplyDamage(30, Now);

        Assert.Equal((30, 15, sheet.HitPointsMax), (result.AbsorbedByTemporary, result.ConcentrationCheckDc, result.HitPointsCurrent));
    }

    [Fact]
    public void Dropping_to_0_hit_points_ends_the_concentration_without_a_save()
    {
        var cleric = ActiveCleric(out _);
        cleric.SetConcentration("bless", Now);

        var result = cleric.ApplyDamage(500, Now);

        Assert.Equal((0, (int?)null, true, "bless"), (result.HitPointsCurrent, result.ConcentrationCheckDc, result.ConcentrationEnded, result.ConcentratingOn));
        Assert.Null(cleric.ConcentratingOnSpellIndex);
    }

    [Fact]
    public void Without_concentration_there_is_no_check_and_setting_0_hit_points_by_hand_also_ends_it()
    {
        var cleric = ActiveCleric(out var sheet);
        Assert.Null(cleric.ApplyDamage(30, Now).ConcentrationCheckDc);

        cleric.SetConcentration("bless", Now);
        cleric.ApplyCombatUpdate(new CombatUpdate { HitPointsCurrent = 0 }, sheet.HitPointsMax, Now);

        Assert.Null(cleric.ConcentratingOnSpellIndex);
    }
}
