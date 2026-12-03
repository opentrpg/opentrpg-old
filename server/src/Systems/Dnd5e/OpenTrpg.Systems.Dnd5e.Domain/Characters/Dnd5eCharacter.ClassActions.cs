using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    private const string BarbarianClass = "barbarian";
    private const string PaladinClass = "paladin";
    private const string WizardClass = "wizard";
    private const string DruidClass = "druid";

    public const int DivineSmiteMinLevel = 2;

    public CharacterResource Rage(DateTimeOffset now)
    {
        RequireClass(BarbarianClass, 1, Strings.SheetRageBarbarianOnly);
        var resource = FindAutoResource(ClassResourceRules.Rage, Strings.SheetFeatureRage);
        return SpendResource(resource.Id, 1, now);
    }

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

    public int LayOnHands(int amount, bool targetSelf, int maxHp, DateTimeOffset now)
    {
        RequireClass(PaladinClass, 1, Strings.SheetLayOnHandsPaladinOnly);
        ValidateAmount(amount);
        var pool = FindAutoResource(ClassResourceRules.LayOnHands, Strings.SheetFeatureLayOnHands);
        if (amount > pool.Remaining)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetLayOnHandsPointsLeft, pool.Remaining));
        }

        pool.SetUsed(pool.Used + amount);
        var healed = 0;
        if (targetSelf)
        {
            var max = Math.Max(0, maxHp);
            healed = Math.Clamp(max - HitPointsCurrent, 0, amount);
            HitPointsCurrent += healed;
        }

        Touch(now);
        return healed;
    }

    public string DivineSmite(int slotLevel, int maxSlots, DateTimeOffset now)
    {
        RequireClass(PaladinClass, DivineSmiteMinLevel, string.Format(Strings.SheetDivineSmiteRequiresPaladin, DivineSmiteMinLevel));
        if (slotLevel is < 1 or > 9)
        {
            throw DomainException.RuleViolation(Strings.SheetSlotLevelOneToNine);
        }

        SpendSpellSlot(slotLevel, 1, maxSlots, now);
        return CombatCalculator.DivineSmiteDice(slotLevel);
    }

    public void ArcaneRecovery(IReadOnlyList<int> slotLevels, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(slotLevels);
        var wizardLevel = RequireClass(WizardClass, 1, Strings.SheetArcaneRecoveryWizardOnly);
        var resource = FindAutoResource(ClassResourceRules.ArcaneRecovery, Strings.SheetFeatureArcaneRecovery);
        RecoverSlots(resource, Strings.SheetFeatureArcaneRecovery, slotLevels, CombatCalculator.ArcaneRecoveryLevels(wizardLevel), CombatCalculator.ArcaneRecoveryMaxSlotLevel, now);
    }

    public void NaturalRecovery(IReadOnlyList<int> slotLevels, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(slotLevels);
        var druidLevel = RequireClass(DruidClass, ClassResourceRules.NaturalRecoveryMinLevel, Strings.SheetNaturalRecoveryDruidOnly);
        if (!ClassResourceRules.IsCircleOfTheLand(_classes.First(c => c.ClassIndex == DruidClass).SubclassIndex))
        {
            throw DomainException.RuleViolation(Strings.SheetNaturalRecoveryCircleOnly);
        }

        var resource = FindAutoResource(ClassResourceRules.NaturalRecovery, Strings.SheetFeatureNaturalRecovery);
        RecoverSlots(resource, Strings.SheetFeatureNaturalRecovery, slotLevels, CombatCalculator.ArcaneRecoveryLevels(druidLevel), CombatCalculator.NaturalRecoveryMaxSlotLevel, now);
    }

    private void RecoverSlots(CharacterResource resource, string label, IReadOnlyList<int> slotLevels, int allowed, int maxSlotLevel, DateTimeOffset now)
    {
        if (resource.Remaining == 0)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetRecoveryAlreadyUsed, label));
        }

        RecoverSpellSlots(label, slotLevels, allowed, maxSlotLevel, now);
        resource.SetUsed(resource.Used + 1);
        Touch(now);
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

    private int RequireClass(string classIndex, int minLevel, string message)
    {
        var level = _classes.FirstOrDefault(c => c.ClassIndex == classIndex)?.Level ?? 0;
        if (level < minLevel)
        {
            throw DomainException.RuleViolation(message);
        }

        return level;
    }

    private CharacterResource FindAutoResource(string key, string label) =>
        _resources.FirstOrDefault(r => r.IsAuto && r.Key == key)
            ?? throw DomainException.RuleViolation(string.Format(Strings.SheetCharacterLacksResource, label));
}
