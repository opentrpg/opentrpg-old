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

    [Fact]
    public void Natural_recovery_needs_a_circle_of_the_land_druid_and_no_slot_of_6th_level()
    {
        var land = WithResources(NewCharacter(Scores(wis: 16), [new ClassEntry("druid", "land", 11)]));
        var moon = WithResources(NewCharacter(Scores(wis: 16), [new ClassEntry("druid", "moon", 11)]));
        var sheet = Sheet(land);
        land.SpendSpellSlot(6, 1, sheet.SpellSlotMax(6), Now);
        land.SpendSpellSlot(3, 1, sheet.SpellSlotMax(3), Now);
        land.SpendSpellSlot(2, 1, sheet.SpellSlotMax(2), Now);
        land.SpendSpellSlot(1, 2, sheet.SpellSlotMax(1), Now);

        Assert.Contains(land.Resources, r => r.Key == ClassResourceRules.NaturalRecovery);
        Assert.DoesNotContain(moon.Resources, r => r.Key == ClassResourceRules.NaturalRecovery);
        Assert.Throws<DomainException>(() => moon.NaturalRecovery([1], Now));
        Assert.Throws<DomainException>(() => land.NaturalRecovery([6], Now));
        Assert.Throws<DomainException>(() => land.NaturalRecovery([3, 2, 1, 1], Now));
        land.NaturalRecovery([3, 2, 1], Now);

        Assert.Equal((1, 0, 0, 1), (land.SpellSlotsUsed(1), land.SpellSlotsUsed(2), land.SpellSlotsUsed(3), land.SpellSlotsUsed(6)));
        Assert.Throws<DomainException>(() => land.NaturalRecovery([1], Now));
        var apprentice = WithResources(NewCharacter(Scores(wis: 16), [new ClassEntry("druid", "land", 1)]));
        Assert.DoesNotContain(apprentice.Resources, r => r.Key == ClassResourceRules.NaturalRecovery);
    }
}
