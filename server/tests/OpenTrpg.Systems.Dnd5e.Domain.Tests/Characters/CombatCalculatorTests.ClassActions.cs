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
    [Fact]
    public void Rage_spends_a_use_and_fails_without_uses_or_without_the_class()
    {
        var barbarian = WithResources(NewCharacter(Scores(), [new ClassEntry("barbarian", null, 1)]));
        var fighter = WithResources(NewCharacter(Scores(), [new ClassEntry("fighter", null, 1)]));

        barbarian.Rage(Now);
        barbarian.Rage(Now);

        Assert.Equal(2, barbarian.Resources.Single(r => r.Key == ClassResourceRules.Rage).Used);
        Assert.Throws<DomainException>(() => barbarian.Rage(Now));
        Assert.Throws<DomainException>(() => fighter.Rage(Now));
    }

    [Fact]
    public void Lay_on_hands_heals_up_to_the_maximum_and_never_exceeds_the_pool()
    {
        var paladin = WithResources(NewCharacter(Scores(con: 10), [new ClassEntry("paladin", null, 2)]));
        var maxHp = Sheet(paladin).HitPointsMax;
        paladin.ApplyCombatUpdate(new CombatUpdate { HitPointsCurrent = maxHp - 3 }, maxHp, Now);

        var healed = paladin.LayOnHands(5, targetSelf: true, maxHp, Now);
        paladin.LayOnHands(4, targetSelf: false, maxHp, Now);

        Assert.Equal(3, healed);
        Assert.Equal(maxHp, paladin.HitPointsCurrent);
        Assert.Equal(9, paladin.Resources.Single(r => r.Key == ClassResourceRules.LayOnHands).Used);
        Assert.Throws<DomainException>(() => paladin.LayOnHands(2, targetSelf: false, maxHp, Now));
        paladin.LayOnHands(1, targetSelf: false, maxHp, Now);
        Assert.Equal(10, paladin.Resources.Single(r => r.Key == ClassResourceRules.LayOnHands).Used);
    }

    [Fact]
    public void Divine_smite_spends_the_slot_and_requires_paladin_2()
    {
        var paladin = WithResources(NewCharacter(Scores(cha: 14), [new ClassEntry("paladin", null, 2)]));
        var novice = WithResources(NewCharacter(Scores(cha: 14), [new ClassEntry("paladin", null, 1), new ClassEntry("wizard", null, 1)]));

        var dice = paladin.DivineSmite(1, Sheet(paladin).SpellSlotMax(1), Now);

        Assert.Equal("2d8", dice);
        Assert.Equal(1, paladin.SpellSlotsUsed(1));
        Assert.Throws<DomainException>(() => novice.DivineSmite(1, Sheet(novice).SpellSlotMax(1), Now));
    }

    [Fact]
    public void Arcane_recovery_restores_slots_once_and_validates_the_levels()
    {
        var wizard = WithResources(NewCharacter(Scores(@int: 16), [new ClassEntry("wizard", null, 5)]));
        var sheet = Sheet(wizard);
        wizard.SpendSpellSlot(1, 2, sheet.SpellSlotMax(1), Now);
        wizard.SpendSpellSlot(2, 1, sheet.SpellSlotMax(2), Now);

        Assert.Throws<DomainException>(() => wizard.ArcaneRecovery([2, 2], Now));
        Assert.Throws<DomainException>(() => wizard.ArcaneRecovery([1, 1, 1], Now));
        Assert.Throws<DomainException>(() => wizard.ArcaneRecovery([], Now));
        wizard.ArcaneRecovery([2, 1], Now);

        Assert.Equal((1, 0), (wizard.SpellSlotsUsed(1), wizard.SpellSlotsUsed(2)));
        Assert.Equal(1, wizard.Resources.Single(r => r.Key == ClassResourceRules.ArcaneRecovery).Used);
        Assert.Throws<DomainException>(() => wizard.ArcaneRecovery([1], Now));
    }

    [Fact]
    public void Arcane_recovery_never_recovers_slots_above_5th_level()
    {
        var wizard = WithResources(NewCharacter(Scores(@int: 16), [new ClassEntry("wizard", null, 20)]));
        var sheet = Sheet(wizard);
        wizard.SpendSpellSlot(6, 1, sheet.SpellSlotMax(6), Now);

        var error = Assert.Throws<DomainException>(() => wizard.ArcaneRecovery([6], Now));

        Assert.Contains("5", error.Message, StringComparison.Ordinal);
    }
}
