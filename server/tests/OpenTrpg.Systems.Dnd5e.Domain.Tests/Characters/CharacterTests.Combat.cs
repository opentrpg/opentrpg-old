using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class CharacterTests
{
    [Fact]
    public void Combat_update_applies_given_fields_and_replaces_conditions()
    {
        var character = NewCharacter();
        character.ApplyCombatUpdate(new CombatUpdate { Conditions = [new CharacterCondition("prone")], Inspiration = true }, 10, Now);

        character.ApplyCombatUpdate(
            new CombatUpdate { HitPointsCurrent = 4, TemporaryHitPoints = 3, DeathSaveFailures = 1, ExhaustionLevel = 2, Conditions = [new CharacterCondition(" poisoned ", "Veneno de araña")] },
            10,
            Now);

        Assert.Equal((4, 3, 0, 1, 2, true), (character.HitPointsCurrent, character.TemporaryHitPoints, character.DeathSaveSuccesses, character.DeathSaveFailures, character.ExhaustionLevel, character.Inspiration));
        Assert.Equal([new CharacterCondition("poisoned", "Veneno de araña")], character.Conditions);
        Assert.Contains("\"index\":\"poisoned\"", character.ConditionsJson);
    }

    [Theory]
    [MemberData(nameof(InvalidCombatUpdates))]
    public void Combat_update_validates_ranges(CombatUpdate update)
    {
        var character = NewCharacter();

        Assert.Throws<DomainException>(() => character.ApplyCombatUpdate(update, 10, Now));
    }

    public static TheoryData<CombatUpdate> InvalidCombatUpdates() => new()
    {
        new CombatUpdate { HitPointsCurrent = 11 },
        new CombatUpdate { HitPointsCurrent = -1 },
        new CombatUpdate { TemporaryHitPoints = -1 },
        new CombatUpdate { DeathSaveSuccesses = 4 },
        new CombatUpdate { DeathSaveFailures = -1 },
        new CombatUpdate { ExhaustionLevel = 7 },
        new CombatUpdate { Conditions = [new CharacterCondition("prone"), new CharacterCondition("prone")] },
        new CombatUpdate { Conditions = [new CharacterCondition("")] },
    };

    [Fact]
    public void Concentration_is_set_and_cleared()
    {
        var character = NewCharacter();

        character.SetConcentration("bless", Now);
        Assert.Equal("bless", character.ConcentratingOnSpellIndex);

        character.SetConcentration(null, Now);
        Assert.Null(character.ConcentratingOnSpellIndex);
    }

    [Fact]
    public void Spell_slots_cannot_be_spent_beyond_the_maximum_nor_restored_beyond_the_spent()
    {
        var character = NewCharacter();

        var slot = character.SpendSpellSlot(1, 2, maxSlots: 3, Now);
        Assert.Equal((1, 2), (slot.Level, slot.Used));
        Assert.Throws<DomainException>(() => character.SpendSpellSlot(1, 2, 3, Now));
        Assert.Throws<DomainException>(() => character.SpendSpellSlot(2, 1, 0, Now));
        Assert.Throws<DomainException>(() => character.SpendSpellSlot(10, 1, 3, Now));
        Assert.Throws<DomainException>(() => character.SpendSpellSlot(1, 0, 3, Now));

        character.RestoreSpellSlot(1, 1, Now);
        Assert.Equal(1, character.SpellSlotsUsed(1));
        Assert.Throws<DomainException>(() => character.RestoreSpellSlot(1, 2, Now));
        Assert.Single(character.SpellSlots);
    }

    [Fact]
    public void Resources_are_spent_restored_and_only_manual_ones_removed()
    {
        var character = NewCharacter(classes: [new ClassEntry("barbarian", null, 1)]);
        character.SyncAutoResources(ClassResourceRules.ForClasses(character.Classes, Sheet(character).AbilityModifiers));
        var rage = character.Resources.Single();
        var wand = character.AddManualResource("  Varita  ", 3, ResourceRecharge.Dawn, Now);

        character.SpendResource(rage.Id, 2, Now);
        Assert.Throws<DomainException>(() => character.SpendResource(rage.Id, 1, Now));
        character.RestoreResource(rage.Id, 1, Now);
        Assert.Equal(1, rage.Used);
        Assert.Throws<DomainException>(() => character.RestoreResource(wand.Id, 1, Now));

        Assert.Equal(("Varita", false, (string?)null), (wand.Name, wand.IsAuto, wand.Key));
        Assert.Throws<DomainException>(() => character.RemoveManualResource(rage.Id, Now));
        character.RemoveManualResource(wand.Id, Now);
        Assert.Equal(DomainErrorKind.NotFound, Assert.Throws<DomainException>(() => character.SpendResource(wand.Id, 1, Now)).Kind);
    }

    [Theory]
    [InlineData("", 1)]
    [InlineData("Varita", 0)]
    [InlineData("Varita", 1000)]
    public void Manual_resources_validate_name_and_max(string name, int max)
    {
        var character = NewCharacter();

        Assert.Throws<DomainException>(() => character.AddManualResource(name, max, ResourceRecharge.LongRest, Now));
    }
}
