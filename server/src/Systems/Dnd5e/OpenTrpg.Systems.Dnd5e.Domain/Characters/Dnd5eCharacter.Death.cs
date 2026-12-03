using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public void Revive(int maxHp, DateTimeOffset now)
    {
        if (!IsDead)
        {
            throw DomainException.RuleViolation(Strings.SheetReviveNotDead);
        }

        IsDead = false;
        DeathSaveSuccesses = 0;
        DeathSaveFailures = 0;
        HitPointsCurrent = Math.Min(1, Math.Max(0, maxHp));
        Touch(now);
    }

    private void Die()
    {
        IsDead = true;
        HitPointsCurrent = 0;
        ConcentratingOnSpellIndex = null;
    }

    private void EnsureAliveFor(CombatUpdate update)
    {
        if (!IsDead)
        {
            return;
        }

        if ((update.DeathSaveSuccesses is { } successes && successes != DeathSaveSuccesses)
            || (update.DeathSaveFailures is { } failures && failures != DeathSaveFailures))
        {
            throw DomainException.RuleViolation(Strings.SheetDeadNoDeathSaves);
        }

        if (update.HitPointsCurrent is > 0)
        {
            throw DomainException.RuleViolation(Strings.SheetDeadNoHealing);
        }
    }
}
