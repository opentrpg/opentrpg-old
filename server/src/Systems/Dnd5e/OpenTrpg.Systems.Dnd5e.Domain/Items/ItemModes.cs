using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Items.ItemJson;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public sealed record WeaponModes(ItemModeRef Active, IReadOnlyList<ItemModeRef> Modes, SwitchCost SwitchCost, string? SwitchText);

public static class ItemModes
{
    public const string ActiveKey = "activeMode";

    public static ItemModeSet? Of(EffectiveItem item)
    {
        ArgumentNullException.ThrowIfNull(item);
        return ItemModeSet.Of(item.System);
    }

    public static EffectiveItem Apply(EffectiveItem item, string? activeMode)
    {
        ArgumentNullException.ThrowIfNull(item);
        if (Text(item.System, ActiveKey) is not null || ItemModeSet.Of(item.System) is not { } set)
        {
            return item;
        }

        var mode = set.Active(activeMode);
        var rules = item.Dnd5e;
        var damage = Object(mode.Weapon, "damage");
        var range = Object(mode.Weapon, "range");
        var extra = new JsonObject(rules.Extra.Select(p => KeyValuePair.Create(p.Key, p.Value?.DeepClone()))) { [ActiveKey] = mode.Key };
        return (item with { Subcategory = Text(mode.Weapon, "subcategory") ?? item.Subcategory }).WithDnd5e(rules with
        {
            DamageDice = Text(damage, "dice"),
            DamageType = Text(damage, "type"),
            VersatileDice = Text(damage, "versatile"),
            Properties = Texts(mode.Weapon, "properties") ?? [],
            RangeNormal = Int(range, "normal"),
            RangeLong = Int(range, "long"),
            Modifiers = [.. rules.Modifiers, .. mode.Modifiers],
            Extra = extra,
        });
    }

    public static EquippedWeapon Apply(EquippedWeapon weapon, string? activeMode)
    {
        ArgumentNullException.ThrowIfNull(weapon);
        var item = Apply(weapon.Item, activeMode);
        if (ItemModeSet.Of(item.System) is not { } set)
        {
            return weapon;
        }

        var mode = set.Active(Text(item.System, ActiveKey));
        var own = mode.Rules;
        return weapon with
        {
            Item = item,
            Rules = weapon.Rules with { Requires = own.Requires, AddAbilityToDamage = own.AddAbilityToDamage },
            ProficiencyAs = mode.ProficiencyAs,
            Modes = new WeaponModes(new ItemModeRef(mode.Key, mode.Name) { Localized = mode.Localized }, set.Refs, set.SwitchCost, set.SwitchText),
        };
    }
}
