using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public void ApplyCombatUpdate(CombatUpdate update, int maxHp, DateTimeOffset now, int deathSaveFailuresToDie = MaxDeathSaves)
    {
        ArgumentNullException.ThrowIfNull(update);

        var max = Math.Max(0, maxHp);
        if (update.HitPointsCurrent is { } hp && (hp < 0 || hp > max))
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetCurrentHitPointsRange, max));
        }

        if (update.TemporaryHitPoints is < 0 or > MaxTemporaryHitPoints)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetTemporaryHitPointsRange, MaxTemporaryHitPoints));
        }

        var maxFailures = Math.Clamp(deathSaveFailuresToDie, MaxDeathSaves, MaxDeathSaveFailures);
        if (update.DeathSaveSuccesses is < 0 or > MaxDeathSaves || update.DeathSaveFailures is < 0 || update.DeathSaveFailures > maxFailures)
        {
            throw DomainException.RuleViolation(update.DeathSaveFailures > maxFailures
                ? string.Format(Strings.SheetDeathSaveFailuresRange, maxFailures)
                : string.Format(Strings.SheetDeathSavesRange, MaxDeathSaves));
        }

        if (update.ExhaustionLevel is < 0 or > MaxExhaustionLevel)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetExhaustionRange, MaxExhaustionLevel));
        }

        var conditions = update.Conditions is null ? null : NormalizeConditions(update.Conditions);
        var concentration = update.ConcentratingOnSpellIndex is null
            ? null
            : NormalizeOptional(update.ConcentratingOnSpellIndex, IndexMaxLength, Strings.SheetLabelSpell);
        if (concentration is not null && (update.HitPointsCurrent ?? HitPointsCurrent) == 0)
        {
            throw DomainException.RuleViolation(Strings.SheetConcentrationAtZeroHitPoints);
        }

        HitPointsCurrent = update.HitPointsCurrent ?? HitPointsCurrent;
        if (update.HitPointsCurrent == 0)
        {
            ConcentratingOnSpellIndex = null;
        }

        if (concentration is not null)
        {
            ConcentratingOnSpellIndex = concentration;
        }

        TemporaryHitPoints = update.TemporaryHitPoints ?? TemporaryHitPoints;
        DeathSaveSuccesses = update.DeathSaveSuccesses ?? DeathSaveSuccesses;
        DeathSaveFailures = update.DeathSaveFailures ?? DeathSaveFailures;
        ExhaustionLevel = update.ExhaustionLevel ?? ExhaustionLevel;
        if (update.InspirationPoints is { } points)
        {
            InspirationPoints = Math.Clamp(points, 0, MaxPoints);
        }
        else if (update.Inspiration is { } inspired)
        {
            InspirationPoints = inspired ? Math.Max(InspirationPoints, 1) : 0;
        }

        Inspiration = InspirationPoints > 0;
        if (update.DesperationPoints is { } desperation)
        {
            DesperationPoints = Math.Clamp(desperation, 0, MaxPoints);
        }
        if (conditions is not null)
        {
            ConditionsJson = JsonSerializer.Serialize(conditions, JsonOptions);
        }

        Touch(now);
    }

    public DamageResult ApplyDamage(int amount, DateTimeOffset now)
    {
        if (amount < 0)
        {
            throw DomainException.RuleViolation(Strings.SheetDamageNegative);
        }

        var absorbed = Math.Min(TemporaryHitPoints, amount);
        TemporaryHitPoints -= absorbed;
        HitPointsCurrent = Math.Max(0, HitPointsCurrent - (amount - absorbed));
        var concentrating = ConcentratingOnSpellIndex;
        int? checkDc = null;
        var ended = false;
        if (concentrating is not null && amount > 0)
        {
            if (HitPointsCurrent == 0)
            {
                ConcentratingOnSpellIndex = null;
                ended = true;
            }
            else
            {
                checkDc = ConcentrationCheckDc(amount);
            }
        }

        Touch(now);
        return new DamageResult(amount, absorbed, HitPointsCurrent, concentrating, checkDc, ended);
    }

    public static int ConcentrationCheckDc(int damage) => Math.Max(10, damage / 2);

    public void Heal(int amount, int maxHp, DateTimeOffset now)
    {
        if (amount < 0)
        {
            throw DomainException.RuleViolation(Strings.SheetHealingNegative);
        }

        if (amount > 0 && HitPointsCurrent == 0)
        {
            DeathSaveSuccesses = 0;
            DeathSaveFailures = 0;
        }

        var max = Math.Max(0, maxHp);
        HitPointsCurrent = Math.Max(HitPointsCurrent, Math.Min(max, HitPointsCurrent + amount));
        Touch(now);
    }

    public void SetConcentration(string? spellIndex, DateTimeOffset now)
    {
        ConcentratingOnSpellIndex = spellIndex is null ? null : NormalizeOptional(spellIndex, IndexMaxLength, Strings.SheetLabelSpell);
        Touch(now);
    }
}
