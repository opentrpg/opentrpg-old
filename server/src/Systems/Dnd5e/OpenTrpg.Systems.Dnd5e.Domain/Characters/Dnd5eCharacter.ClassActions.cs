using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{

    public int CastWithHitPoints(string resourceKey, string resourceName, int hitPointCost, DateTimeOffset now)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(resourceKey);
        var uses = FindAutoResource(resourceKey, resourceName);
        if (uses.Remaining == 0)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetResourceNameExhausted, resourceName));
        }

        var cost = Math.Max(0, hitPointCost);
        if (cost > HitPointsCurrent)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetNotEnoughHitPoints, cost, HitPointsCurrent));
        }

        uses.SetUsed(uses.Used + 1);
        HitPointsCurrent -= cost;
        Touch(now);
        return cost;
    }

    public void RecoverSpellSlots(string label, IReadOnlyList<int> slotLevels, int allowed, int maxSlotLevel, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(slotLevels);
        if (slotLevels.Count == 0)
        {
            throw DomainException.RuleViolation(Strings.SheetRecoverAtLeastOneSlot);
        }

        if (slotLevels.Any(l => l < 1))
        {
            throw DomainException.RuleViolation(Strings.SheetSlotLevelAtLeastOne);
        }

        if (slotLevels.Any(l => l > maxSlotLevel))
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetRecoveryMaxSlotLevel, label, maxSlotLevel));
        }

        if (slotLevels.Sum() > allowed)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetRecoveryMaxLevels, label, allowed));
        }

        var byLevel = slotLevels.GroupBy(l => l).ToDictionary(g => g.Key, g => g.Count());
        foreach (var (level, count) in byLevel)
        {
            if (count > SpellSlotsUsed(level))
            {
                throw DomainException.RuleViolation(string.Format(Strings.SheetNotEnoughSlotsToRecover, level));
            }
        }

        foreach (var (level, count) in byLevel)
        {
            GetOrCreateSlot(level).SetUsed(SpellSlotsUsed(level) - count);
        }

        Touch(now);
    }

    private CharacterResource FindAutoResource(string key, string label) =>
        _resources.FirstOrDefault(r => r.IsAuto && r.Key == key)
            ?? throw DomainException.RuleViolation(string.Format(Strings.SheetCharacterLacksResource, label));
}
