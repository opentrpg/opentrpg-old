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
    public int HitDiceRemaining(string classIndex)
    {
        var level = _classes.FirstOrDefault(c => c.ClassIndex == classIndex)?.Level ?? 0;
        return Math.Max(0, level - HitDiceUsed.GetValueOrDefault(classIndex));
    }

    public ShortRestResult ShortRest(
        IReadOnlyDictionary<string, int> hitDiceToSpend,
        IReadOnlyDictionary<string, int> hitDieByClass,
        int conModifier,
        int maxHp,
        IDiceRoller dice,
        DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(hitDiceToSpend);
        ArgumentNullException.ThrowIfNull(hitDieByClass);
        ArgumentNullException.ThrowIfNull(dice);
        ClearStates();

        foreach (var (classIndex, count) in hitDiceToSpend)
        {
            if (count < 0)
            {
                throw DomainException.RuleViolation(Strings.SheetHitDiceNegative);
            }

            if (!_classes.Any(c => c.ClassIndex == classIndex))
            {
                throw DomainException.RuleViolation(string.Format(Strings.SheetCharacterLacksClass, classIndex));
            }

            if (count > HitDiceRemaining(classIndex))
            {
                throw DomainException.RuleViolation(string.Format(Strings.SheetNotEnoughHitDice, classIndex));
            }

            if (count > 0 && !hitDieByClass.ContainsKey(classIndex))
            {
                throw new ArgumentException($"Missing hit die size for class '{classIndex}'.", nameof(hitDieByClass));
            }
        }

        var max = Math.Max(0, maxHp);
        var used = new Dictionary<string, int>(HitDiceUsed, StringComparer.Ordinal);
        var rolls = new List<HitDieRoll>();
        var restored = 0;
        foreach (var (classIndex, count) in hitDiceToSpend)
        {
            var die = count > 0 ? hitDieByClass[classIndex] : 0;
            for (var i = 0; i < count; i++)
            {
                var roll = dice.Roll(die);
                var healing = Math.Max(0, roll + conModifier);
                rolls.Add(new HitDieRoll(classIndex, die, roll, healing));
                var gained = Math.Min(healing, Math.Max(0, max - HitPointsCurrent));
                HitPointsCurrent += gained;
                restored += gained;
            }

            if (count > 0)
            {
                used[classIndex] = used.GetValueOrDefault(classIndex) + count;
            }
        }

        SetHitDiceUsed(used);
        foreach (var resource in _resources.Where(r => r.Recharge is ResourceRecharge.ShortRest or ResourceRecharge.Initiative))
        {
            resource.SetUsed(0);
        }

        foreach (var resource in _resources)
        {
            resource.AfterRest(RestKind.Short);
        }

        _spellSlots.FirstOrDefault(s => s.Level == SpellSlotState.PactLevel)?.SetUsed(0);
        Touch(now);
        return new ShortRestResult(rolls, restored);
    }

    public ShortRestResult ShortRest(IReadOnlyDictionary<string, int> hitDiceToSpend, CharacterSheet sheet, IDiceRoller dice, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(sheet);
        return ShortRest(
            hitDiceToSpend,
            sheet.HitDice.ToDictionary(h => h.ClassIndex, h => h.Die, StringComparer.Ordinal),
            sheet.Modifier(Abilities.Con),
            sheet.HitPointsMax,
            dice,
            now);
    }

    public void LongRest(int maxHp, DateTimeOffset now, bool allHitDice = false)
    {
        HitPointsCurrent = Math.Max(0, maxHp);
        ClearStates();

        foreach (var slot in _spellSlots)
        {
            slot.SetUsed(0);
        }

        foreach (var resource in _resources.Where(r => r.Recharge is ResourceRecharge.ShortRest or ResourceRecharge.LongRest or ResourceRecharge.Initiative))
        {
            resource.SetUsed(0);
        }

        foreach (var resource in _resources)
        {
            resource.AfterRest(RestKind.Long);
        }

        var toRecover = allHitDice ? int.MaxValue : Math.Max(1, TotalLevel / 2);
        var used = new Dictionary<string, int>(HitDiceUsed, StringComparer.Ordinal);
        foreach (var characterClass in OrderedClasses)
        {
            if (toRecover == 0)
            {
                break;
            }

            var spent = used.GetValueOrDefault(characterClass.ClassIndex);
            var recovered = Math.Min(spent, toRecover);
            used[characterClass.ClassIndex] = spent - recovered;
            toRecover -= recovered;
        }

        SetHitDiceUsed(used);
        ExhaustionLevel = Math.Max(0, ExhaustionLevel - 1);
        DeathSaveSuccesses = 0;
        DeathSaveFailures = 0;
        ConcentratingOnSpellIndex = null;
        Touch(now);
    }
}
