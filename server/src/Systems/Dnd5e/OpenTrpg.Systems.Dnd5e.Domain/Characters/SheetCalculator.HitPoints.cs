using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class SheetCalculator
{
    private static BreakdownBuilder AverageHitPoints(List<ResolvedClass> classes, int conModifier, IReadOnlyDictionary<(string ClassIndex, int Level), int> rolls)
    {
        var builder = new BreakdownBuilder();
        var conTotal = 0;
        for (var i = 0; i < classes.Count; i++)
        {
            var die = classes[i].Info.HitDie;
            var classIndex = classes[i].Level.ClassIndex;
            var classLevel = classes[i].Level.Level;
            var total = 0;
            var rolled = new List<int>();
            for (var level = 1; level <= classLevel; level++)
            {
                if (i == 0 && level == 1)
                {
                    total += Math.Max(1, die + conModifier);
                }
                else if (rolls.TryGetValue((classIndex, level), out var roll))
                {
                    rolled.Add(roll);
                    total += Math.Max(1, roll + conModifier);
                }
                else
                {
                    total += Math.Max(1, die / 2 + 1 + conModifier);
                }
            }

            conTotal += classLevel * conModifier;
            var rollsText = rolled.Count == 0 ? string.Empty : string.Format(Strings.SheetHitDieRollsText, string.Join(", ", rolled));
            builder.Add(
                BreakdownSources.Class,
                string.Format(Strings.SheetHitPointsClassPart, BreakdownLabels.Class(classIndex, classes[i].Info.Name), classLevel, die, rollsText),
                total - classLevel * conModifier);
        }

        return classes.Count == 0 ? builder : builder.Add(BreakdownSources.Ability, BreakdownLabels.Ability(Abilities.Con), conTotal);
    }

    private static (IReadOnlyList<int> Slots, int CasterLevel) CalculateSpellSlots(List<ResolvedClass> classes)
    {
        var casters = classes
            .Where(c => !IsPact(c.Info) && c.Level.Level >= c.Info.SpellcastingFromLevel
                && (c.Info.SpellcastingLevel > 0 || (c.Info.SpellcastingAbility is not null && c.Info.SlotsByLevel(c.Level.Level).Any(s => s > 0))))
            .ToList();
        var auxiliary = classes.Count(c => c.Info.CountsAsCasterLevel);
        switch (casters.Count)
        {
            case 0:
                return (new int[9], 0);
            case 1:
                var single = casters[0];
                return ([.. single.Info.SlotsByLevel(Math.Min(single.Level.Level + auxiliary, AbilityRules.MaxLevel))], 0);
            default:
                var casterLevel = casters.Where(c => c.Info.SpellcastingLevel > 0).Sum(c => c.Level.Level / c.Info.SpellcastingLevel) + auxiliary;
                var slots = SpellSlotTables.MulticlassSlots(Math.Min(casterLevel, AbilityRules.MaxLevel)).ToArray();
                foreach (var own in casters.Where(c => c.Info.SpellcastingLevel == 0))
                {
                    var table = own.Info.SlotsByLevel(own.Level.Level);
                    for (var i = 0; i < slots.Length && i < table.Count; i++)
                    {
                        slots[i] += table[i];
                    }
                }

                return (slots, casterLevel);
        }
    }

    private static PactMagicValue? CalculatePactMagic(List<ResolvedClass> classes)
    {
        var pact = classes.FirstOrDefault(c => IsPact(c.Info));
        if (pact is null)
        {
            return null;
        }

        var slots = pact.Info.SlotsByLevel(pact.Level.Level);
        for (var level = slots.Count; level >= 1; level--)
        {
            if (slots[level - 1] > 0)
            {
                return new PactMagicValue(level, slots[level - 1]);
            }
        }

        return null;
    }
}
