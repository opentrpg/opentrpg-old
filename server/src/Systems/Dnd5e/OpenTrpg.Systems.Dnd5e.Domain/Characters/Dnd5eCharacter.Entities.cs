using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public DamageResult ApplyDamage(int amount, DateTimeOffset now, CharacterEntity? form)
    {
        if (amount < 0)
        {
            throw DomainException.RuleViolation(Strings.SheetDamageNegative);
        }

        FormDamage? formDamage = null;
        var own = amount;
        if (form is { IsForm: true })
        {
            var hit = form.TakeDamage(amount, now);
            var reverted = form.HitPointsCurrent == 0;
            own = reverted ? hit.Overflow : 0;
            formDamage = new FormDamage(form.Id, hit.Absorbed + hit.Taken, form.HitPointsCurrent, reverted, own);
        }

        var absorbed = Math.Min(TemporaryHitPoints, own);
        TemporaryHitPoints -= absorbed;
        HitPointsCurrent = Math.Max(0, HitPointsCurrent - (own - absorbed));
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
        return new DamageResult(amount, absorbed, HitPointsCurrent, concentrating, checkDc, ended) { Form = formDamage };
    }

    public int SpendHitDiceOnEntity(
        IReadOnlyDictionary<string, int> hitDice,
        IReadOnlyDictionary<string, int> hitDieByClass,
        IDiceRoller dice,
        Func<int, int> healingPerDie,
        DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(hitDice);
        ArgumentNullException.ThrowIfNull(hitDieByClass);
        ArgumentNullException.ThrowIfNull(dice);
        ArgumentNullException.ThrowIfNull(healingPerDie);
        foreach (var (classIndex, count) in hitDice)
        {
            if (count < 0 || count > HitDiceRemaining(classIndex) || (count > 0 && !hitDieByClass.ContainsKey(classIndex)))
            {
                throw DomainException.RuleViolation(string.Format(Strings.SheetNotEnoughHitDice, classIndex));
            }
        }

        var used = new Dictionary<string, int>(HitDiceUsed, StringComparer.Ordinal);
        var total = 0;
        foreach (var (classIndex, count) in hitDice.Where(d => d.Value > 0))
        {
            for (var i = 0; i < count; i++)
            {
                total += Math.Max(0, healingPerDie(dice.Roll(hitDieByClass[classIndex])));
            }

            used[classIndex] = used.GetValueOrDefault(classIndex) + count;
        }

        SetHitDiceUsed(used);
        Touch(now);
        return total;
    }
}
