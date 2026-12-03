using System.Globalization;
using System.Text;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record EquippedWeapon(Guid? ItemId, string? TemplateIndex, EffectiveItem Item, bool Attuned = false)
{
    public WeaponRules Rules { get; init; } = WeaponRules.None;

    public IReadOnlyList<EnhancementBonus> EnhancementBonuses { get; init; } = [];

    public string? ProficiencyAs { get; init; }

    public WeaponModes? Modes { get; init; }
}

public sealed record AttackValue(
    Guid? ItemId,
    string Name,
    int AttackBonus,
    string Damage,
    string? DamageType,
    string? VersatileDamage,
    string? Range,
    IReadOnlyList<string> Properties,
    string? Notes,
    ValueBreakdown AttackBreakdown,
    ValueBreakdown DamageBreakdown)
{
    public int CriticalRange { get; init; } = SheetCalculator.DefaultCriticalRange;

    public string? CriticalRangeSource { get; init; }

    public IReadOnlyList<string> Warnings { get; init; } = [];

    public bool Natural { get; init; }

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    public PowerAttackValue? PowerAttack { get; init; }

    public string Ability { get; init; } = Abilities.Str;

    public bool Melee { get; init; } = true;

    public string DamageDice { get; init; } = string.Empty;

    public string? VersatileDice { get; init; }

    public ConditionContext? Conditions { get; init; }

    public WeaponModes? Modes { get; init; }

    public AttackValue With(IReadOnlyList<StateAttackModifier> modifiers)
    {
        ArgumentNullException.ThrowIfNull(modifiers);
        var applying = modifiers.Where(m => m.Applies(this)).ToList();
        var attack = applying.Where(m => m.Kind == PanelStateModifier.AttackBonus).ToList();
        var damage = applying.Where(m => m.Kind == PanelStateModifier.DamageBonus).ToList();
        if (attack.Count == 0 && damage.Count == 0)
        {
            return this;
        }

        var attackBreakdown = Add(AttackBreakdown, attack);
        var damageBreakdown = Add(DamageBreakdown, damage);
        return this with
        {
            AttackBonus = attackBreakdown.Total,
            AttackBreakdown = attackBreakdown,
            DamageBreakdown = damageBreakdown,
            Damage = DamageDice.Length == 0 ? Damage : CombatCalculator.FormatDamage(DamageDice, damageBreakdown.Total),
            VersatileDamage = VersatileDice is null || VersatileDamage is null
                ? VersatileDamage
                : CombatCalculator.FormatDamage(VersatileDice, damageBreakdown.Total - DamageBreakdown.Total + VersatileBonus()),
        };
    }

    private int VersatileBonus()
    {
        var bonus = VersatileDamage!.Length > VersatileDice!.Length ? VersatileDamage[VersatileDice.Length..] : "0";
        return int.TryParse(bonus, System.Globalization.NumberStyles.AllowLeadingSign, System.Globalization.CultureInfo.InvariantCulture, out var value) ? value : 0;
    }

    private static ValueBreakdown Add(ValueBreakdown breakdown, IReadOnlyList<StateAttackModifier> modifiers) =>
        modifiers.Count == 0
            ? breakdown
            : new ValueBreakdown(
                breakdown.Total + modifiers.Sum(m => m.Value),
                [.. breakdown.Parts, .. modifiers.Select(m => new BreakdownPart(BreakdownSources.Feature, m.Label, m.Value) { Condition = ConditionText.Describe(m.Condition) })]);
}

public sealed record StateAttackModifier(string Kind, int Value, Condition? Condition, string Label)
{
    public bool Applies(AttackValue attack)
    {
        ArgumentNullException.ThrowIfNull(attack);
        return ConditionEvaluator.Holds(Condition, attack.Conditions);
    }
}

public sealed record PowerAttackValue(int AttackPenalty, int DamageBonus, string Source);
