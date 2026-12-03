using OpenTrpg.Core.Domain.Common;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class DeathTests
{
    private const int MaxHp = 20;

    private static Dnd5eCharacter Dying(int failures = 2)
    {
        var character = NewCharacter();
        character.ApplyCombatUpdate(new CombatUpdate { HitPointsCurrent = 0, DeathSaveFailures = failures }, MaxHp, Now);
        return character;
    }

    [Fact]
    public void Reaching_the_failures_to_die_kills_the_character()
    {
        var character = Dying();

        character.ApplyCombatUpdate(new CombatUpdate { DeathSaveFailures = 3 }, MaxHp, Now);

        Assert.True(character.IsDead);
    }

    [Fact]
    public void A_class_that_raises_the_failures_to_die_stays_alive_until_that_number()
    {
        var character = Dying();

        character.ApplyCombatUpdate(new CombatUpdate { DeathSaveFailures = 3 }, MaxHp, Now, deathSaveFailuresToDie: 5);
        Assert.False(character.IsDead);

        character.ApplyCombatUpdate(new CombatUpdate { DeathSaveFailures = 5 }, MaxHp, Now, deathSaveFailuresToDie: 5);
        Assert.True(character.IsDead);
    }

    [Fact]
    public void A_dead_character_accepts_no_death_save_marks_nor_hit_points()
    {
        var character = Dying(3);

        Assert.Throws<DomainException>(() => character.ApplyCombatUpdate(new CombatUpdate { DeathSaveSuccesses = 1 }, MaxHp, Now));
        Assert.Throws<DomainException>(() => character.ApplyCombatUpdate(new CombatUpdate { DeathSaveFailures = 0 }, MaxHp, Now));
        Assert.Throws<DomainException>(() => character.ApplyCombatUpdate(new CombatUpdate { HitPointsCurrent = 5 }, MaxHp, Now));
        Assert.Equal((0, 3), (character.HitPointsCurrent, character.DeathSaveFailures));
    }

    [Fact]
    public void Healing_and_rests_do_not_bring_a_dead_character_back()
    {
        var character = Dying(3);

        character.Heal(10, MaxHp, Now);
        character.LongRest(MaxHp, Now);

        Assert.True(character.IsDead);
        Assert.Equal((0, 3), (character.HitPointsCurrent, character.DeathSaveFailures));
    }

    [Fact]
    public void Revive_returns_the_character_to_life_with_one_hit_point_and_clean_death_saves()
    {
        var character = Dying(3);

        character.Revive(MaxHp, Now);

        Assert.False(character.IsDead);
        Assert.Equal((1, 0, 0), (character.HitPointsCurrent, character.DeathSaveSuccesses, character.DeathSaveFailures));
        Assert.Throws<DomainException>(() => character.Revive(MaxHp, Now));
    }
}
