using System.Globalization;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record InstalledWeapon(EntitySlotRule Slot, EquippedWeapon Weapon, AppliedEntityUpgrade? Enhancement);

public static class EntityInstalledLines
{
    private const string TwoHandedProperty = "two-handed";

    public static AttackDto Line(InstalledWeapon installed, string? ability, CharacterSheet pilot, Func<string, string> propertyName)
    {
        ArgumentNullException.ThrowIfNull(installed);
        ArgumentNullException.ThrowIfNull(pilot);
        var item = installed.Weapon.Item;
        var rules = item.Dnd5e;
        var slot = installed.Slot;
        var ranged = CombatCalculator.IsRanged(item);
        var used = ability ?? (ranged ? Abilities.Dex : Abilities.Str);
        var modifier = pilot.Modifier(used);
        var enhancement = installed.Enhancement?.Rule.InstalledEnhancement;
        var enhancementLabel = installed.Enhancement is { } applied ? $"{applied.Name} ({item.Name})" : string.Empty;

        var attackParts = new List<BreakdownPart>();
        if (slot.Proficient)
        {
            attackParts.Add(new BreakdownPart(BreakdownSources.Proficiency, BreakdownLabels.Proficiency, pilot.ProficiencyBonus));
        }

        var abilityPart = new BreakdownPart(BreakdownSources.Ability, BreakdownLabels.Ability(used), modifier);
        attackParts.Add(abilityPart);
        var damageParts = new List<BreakdownPart> { abilityPart };
        Add(attackParts, BreakdownSources.Item, item.Name, rules.AttackBonus);
        Add(damageParts, BreakdownSources.Item, item.Name, rules.DamageBonus);
        Add(attackParts, BreakdownSources.Entity, enhancementLabel, enhancement?.Sum(ItemModifierKind.AttackBonus) ?? 0);
        Add(damageParts, BreakdownSources.Entity, enhancementLabel, enhancement?.Sum(ItemModifierKind.DamageBonus) ?? 0);

        var dice = slot.TwoHanded && rules.VersatileDice is { Length: > 0 } versatile ? versatile : rules.DamageDice ?? string.Empty;
        var damageBonus = damageParts.Sum(p => p.Value);
        var properties = rules.Properties.Concat(enhancement?.Properties ?? []).ToList();
        if (slot.TwoHanded && !properties.Contains(TwoHandedProperty, StringComparer.OrdinalIgnoreCase))
        {
            properties.Add(TwoHandedProperty);
        }

        var notes = new List<string>();
        if (ranged && ReloadLabel(slot, rules.Properties, propertyName) is { } reload)
        {
            notes.Add(reload);
        }

        if (enhancement?.Text is { } text)
        {
            notes.Add(text);
        }

        var modes = installed.Weapon.Modes;
        return new AttackDto(
            installed.Weapon.ItemId, item.Name, attackParts.Sum(p => p.Value), dice.Length == 0 ? dice : CombatCalculator.FormatDamage(dice, damageBonus),
            rules.DamageType, null, Range(rules.RangeNormal, rules.RangeLong), [.. properties.Distinct(StringComparer.OrdinalIgnoreCase)],
            notes.Count == 0 ? null : string.Join(" · ", notes),
            ValueBreakdownDto.From(new ValueBreakdown(attackParts.Sum(p => p.Value), attackParts)),
            ValueBreakdownDto.From(new ValueBreakdown(damageBonus, damageParts)))
        {
            Source = EntityCombat.Source,
            Mode = modes is null ? null : new AttackModeDto(modes.Active.Key, modes.Active.Name),
            Modes = modes?.Modes.Select(m => new AttackModeDto(m.Key, m.Name)).ToList() ?? [],
            SwitchCost = modes?.SwitchCost.ToString(),
            SwitchText = modes?.SwitchText,
        };
    }

    public static IReadOnlyList<string> ReloadLabels(EntitySlotRule slot, Func<string, string> propertyName)
    {
        ArgumentNullException.ThrowIfNull(slot);
        return [.. slot.Reload.Select(r => Label(r, propertyName))];
    }

    private static string? ReloadLabel(EntitySlotRule slot, IReadOnlyList<string> properties, Func<string, string> propertyName)
    {
        var matching = slot.Reload.Where(r => r.WhenProperty is { } property && properties.Contains(property, StringComparer.OrdinalIgnoreCase)).ToList();
        var chosen = matching.Count > 0 ? matching : slot.Reload.Where(r => r.WhenProperty is null).ToList();
        return chosen.Count == 0 ? null : string.Format(Strings.CharEntityReload, string.Join(", ", chosen.Select(r => Label(r, propertyName))));
    }

    private static string Label(EntityReloadRule reload, Func<string, string> propertyName)
    {
        var cost = EntityViews.CostLabel(reload.ActionKind);
        var text = reload.Count == 1 ? cost : string.Format(Strings.CharEntityReloadCount, reload.Count, cost);
        return reload.WhenProperty is { } property ? string.Format(Strings.CharEntityReloadWith, text, propertyName(property)) : text;
    }

    private static void Add(List<BreakdownPart> parts, string source, string label, int value)
    {
        if (value != 0)
        {
            parts.Add(new BreakdownPart(source, label, value));
        }
    }

    private static string? Range(int? normal, int? far) => (normal, far) switch
    {
        ({ } n, { } l) => string.Format(CultureInfo.InvariantCulture, "{0}/{1}", n, l),
        ({ } n, null) => n.ToString(CultureInfo.InvariantCulture),
        _ => null,
    };
}
