using System.Globalization;
using System.Text;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record EquippedWeapon(Guid? ItemId, string? TemplateIndex, EffectiveItem Item, bool Attuned = false)
{
    public WeaponRules Rules { get; init; } = WeaponRules.None;

    public IReadOnlyList<EnhancementBonus> EnhancementBonuses { get; init; } = [];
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

    public PowerAttackValue? PowerAttack { get; init; }
}

public sealed record PowerAttackValue(int AttackPenalty, int DamageBonus, string Source);

public sealed record WeaponContext(bool Ranged, bool TwoHanded, bool OtherWeaponEquipped)
{
    public bool Firearm { get; init; }
}
