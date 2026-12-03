using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class ModifierConditions
{
    public const string WearingArmor = "wearingArmor";

    public const string RangedWeapon = "rangedWeapon";

    public const string OneHandedMeleeNoOtherWeapon = "oneHandedMeleeNoOtherWeapon";

    public const string TwoHandedMelee = "twoHandedMelee";

    public const string TwoWeaponFighting = "twoWeaponFighting";

    public const string NoArmor = "noArmor";

    public const string NoArmorNoShield = "noArmorNoShield";

    public const string Firearm = "firearm";

    public const string Cantrip = "cantrip";

    public static IReadOnlyList<string> All { get; } =
        [WearingArmor, RangedWeapon, OneHandedMeleeNoOtherWeapon, TwoHandedMelee, TwoWeaponFighting, NoArmor, NoArmorNoShield, Firearm, Cantrip];

    public static bool IsValid(string? condition) => condition is null || All.Contains(condition, StringComparer.Ordinal);

    public static string Describe(string condition) => condition switch
    {
        WearingArmor => Strings.CatalogConditionWearingArmor,
        RangedWeapon => Strings.CatalogConditionRangedWeapon,
        OneHandedMeleeNoOtherWeapon => Strings.CatalogConditionOneHandedMelee,
        TwoHandedMelee => Strings.CatalogConditionTwoHandedMelee,
        TwoWeaponFighting => Strings.CatalogConditionTwoWeaponFighting,
        NoArmor => Strings.CatalogConditionNoArmor,
        NoArmorNoShield => Strings.CatalogConditionNoArmorNoShield,
        Firearm => Strings.CatalogConditionFirearm,
        Cantrip => Strings.CatalogConditionCantrip,
        _ => condition,
    };
}
