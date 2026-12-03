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
    public int SpellSlotsUsed(int level) => _spellSlots.FirstOrDefault(s => s.Level == level)?.Used ?? 0;

    public SpellSlotState SpendSpellSlot(int level, int amount, int maxSlots, DateTimeOffset now)
    {
        ValidateSlotLevel(level);
        ValidateAmount(amount);

        var used = SpellSlotsUsed(level);
        if (used + amount > maxSlots)
        {
            throw DomainException.RuleViolation(level == SpellSlotState.PactLevel
                ? Strings.SheetPactSlotsExhausted
                : string.Format(Strings.SheetSpellSlotsExhausted, level));
        }

        var slot = GetOrCreateSlot(level);
        slot.SetUsed(used + amount);
        Touch(now);
        return slot;
    }

    public SpellSlotState RestoreSpellSlot(int level, int amount, DateTimeOffset now)
    {
        ValidateSlotLevel(level);
        ValidateAmount(amount);

        var used = SpellSlotsUsed(level);
        if (amount > used)
        {
            throw DomainException.RuleViolation(level == SpellSlotState.PactLevel
                ? Strings.SheetNoPactSlotsToRestore
                : string.Format(Strings.SheetNoSpellSlotsToRestore, level));
        }

        var slot = GetOrCreateSlot(level);
        slot.SetUsed(used - amount);
        Touch(now);
        return slot;
    }

    public CharacterResource SpendResource(Guid resourceId, int amount, DateTimeOffset now, int? cap = null)
    {
        ValidateAmount(amount);
        var resource = FindResource(resourceId);
        if (cap is { } limit && amount > limit)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetResourceSpendCap, LabelOf(resource), limit));
        }

        if (resource.Used + amount > resource.Max)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetResourceExhausted, LabelOf(resource)));
        }

        resource.SetUsed(resource.Used + amount);
        Touch(now);
        return resource;
    }

    public CharacterResource RestoreResource(Guid resourceId, int amount, DateTimeOffset now)
    {
        ValidateAmount(amount);
        var resource = FindResource(resourceId);
        if (amount > resource.Used)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetNoResourceUsesToRestore, LabelOf(resource)));
        }

        resource.SetUsed(resource.Used - amount);
        Touch(now);
        return resource;
    }

    public int RechargeOnInitiative(DateTimeOffset now, IDiceRoller? dice = null) => Recharge(RechargeScopes.Initiative, now, dice);

    public int Recharge(IReadOnlySet<RechargeKind> kinds, DateTimeOffset now, IDiceRoller? dice = null)
    {
        var recharged = RechargeAll(kinds, now, dice ?? RandomDiceRoller.Instance);
        Touch(now);
        return recharged;
    }

    private int RechargeAll(IReadOnlySet<RechargeKind> kinds, DateTimeOffset now, IDiceRoller dice)
    {
        ArgumentNullException.ThrowIfNull(kinds);
        var recharged = _resources.Where(r => kinds.Contains(r.Recharge) && r.Used > 0).ToList();
        foreach (var resource in recharged)
        {
            resource.SetUsed(Math.Max(0, resource.Used - ResourceRegain.Amount(resource.Regain, resource.Max, dice)));
        }

        return recharged.Count + RechargeItems(kinds, now, dice) + ResetCounters(kinds);
    }

    public bool RollResourceRecharge(Guid resourceId, RechargeRoll roll, int value, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(roll);
        var resource = FindResource(resourceId);
        if (value < 1 || value > roll.Die)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetRechargeRollRange, roll.Dice, roll.Die));
        }

        if (value < roll.Min)
        {
            return false;
        }

        resource.SetUsed(0);
        Touch(now);
        return true;
    }

    public bool RestRollsPending => _resources.Any(r => r.RollsPending);

    public CharacterResource RecordResourceRolls(Guid resourceId, IReadOnlyList<int> values, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(values);
        var resource = FindResource(resourceId);
        resource.RecordRolls(values);
        Touch(now);
        return resource;
    }

    public CharacterResource AddManualResource(string name, int max, RechargeKind recharge, DateTimeOffset now)
    {
        var trimmed = (name ?? string.Empty).Trim();
        if (trimmed.Length is 0 or > CharacterResource.NameMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetResourceNameLength, CharacterResource.NameMaxLength));
        }

        if (max is < 1 or > CharacterResource.MaxUses)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetResourceMaxUsesRange, CharacterResource.MaxUses));
        }

        if (!Enum.IsDefined(recharge) || recharge == RechargeKind.Custom)
        {
            throw DomainException.RuleViolation(Strings.SheetRechargeTypeInvalid);
        }

        var resource = CharacterResource.CreateManual(Id, trimmed, max, recharge);
        _resources.Add(resource);
        Touch(now);
        return resource;
    }

    public void RemoveManualResource(Guid resourceId, DateTimeOffset now)
    {
        var resource = FindResource(resourceId);
        if (resource.IsAuto)
        {
            throw DomainException.RuleViolation(Strings.SheetAutoResourceNotRemovable);
        }

        _resources.Remove(resource);
        Touch(now);
    }

    public void SyncAutoResources(IEnumerable<ResourceTemplate> templates)
    {
        ArgumentNullException.ThrowIfNull(templates);

        var byKey = templates
            .GroupBy(t => t.Key, StringComparer.Ordinal)
            .Select(g => g.MaxBy(t => t.Max)!)
            .ToDictionary(t => t.Key, StringComparer.Ordinal);

        _resources.RemoveAll(r => r.IsAuto && (r.Key is null || !byKey.ContainsKey(r.Key)));

        foreach (var template in byKey.Values)
        {
            var existing = _resources.FirstOrDefault(r => r.IsAuto && r.Key == template.Key);
            if (existing is null)
            {
                _resources.Add(CharacterResource.CreateAuto(Id, template));
            }
            else
            {
                existing.UpdateFromTemplate(template);
            }
        }
    }
}
