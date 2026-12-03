using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static class EntityUpgrades
{
    public static IReadOnlyList<AppliedEntityUpgrade> Collect(Dnd5eCharacter character, IEnumerable<OptionDefinition> options, string entityKey, Func<OptionDefinition, string>? name = null)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(options);
        var levels = character.ActivePicks()
            .Where(p => p.SetId is not null)
            .GroupBy(p => p.Item.Index, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => g.Min(p => p.Level), StringComparer.Ordinal);
        var held = ChoiceEffects.OptionIndexes(character).ToHashSet(StringComparer.Ordinal);
        return options
            .Where(o => held.Contains(o.Index))
            .DistinctBy(o => o.Index, StringComparer.Ordinal)
            .Select(o => (Option: o, Upgrade: o.EntityUpgrade))
            .Where(o => o.Upgrade is not null && o.Upgrade.Entity == entityKey)
            .Select(o => new AppliedEntityUpgrade(o.Option.Index, name?.Invoke(o.Option) ?? o.Option.Name, levels.GetValueOrDefault(o.Option.Index, character.TotalLevel), o.Upgrade!)
            {
                Resource = o.Option.Resource,
            })
            .OrderBy(u => u.Level)
            .ThenBy(u => u.Index, StringComparer.Ordinal)
            .ToList();
    }

    public static EntityRule Apply(EntityRule rule, IReadOnlyList<AppliedEntityUpgrade> upgrades, IReadOnlyCollection<string> togglesOn)
    {
        ArgumentNullException.ThrowIfNull(rule);
        ArgumentNullException.ThrowIfNull(upgrades);
        ArgumentNullException.ThrowIfNull(togglesOn);
        var stat = rule.StatBlock;
        var size = stat.Size;
        var speed = new Dictionary<string, int>(stat.Speed, StringComparer.Ordinal);
        var abilities = new Dictionary<string, int>(stat.Abilities, StringComparer.Ordinal);
        var senses = new Dictionary<string, int>(stat.Senses, StringComparer.Ordinal);
        var attacks = stat.Attacks.ToList();
        var resistances = stat.DamageResistances.ToList();
        var seats = rule.Seats.ToList();
        var slots = rule.Slots.ToList();
        var toggles = new List<EntityToggleRule>();
        var modifiers = new List<EntityLabelledModifier>();
        var armorClass = new List<EntityArmorClassPart>();
        foreach (var upgrade in upgrades)
        {
            var patch = upgrade.Rule.StatBlock;
            size = patch?.Size ?? size;
            Copy(patch?.Speed, speed);
            Copy(patch?.Abilities, abilities);
            Copy(patch?.Senses, senses);
            attacks.AddRange(patch?.Attacks ?? []);
            resistances.AddRange((patch?.DamageResistances ?? []).Where(r => !resistances.Contains(r, StringComparer.Ordinal)));
            seats.AddRange(upgrade.Rule.Seats.Where(s => seats.All(o => o.Key != s.Key)));
            slots.AddRange(upgrade.Rule.Slots.Where(s => slots.All(o => o.Key != s.Key)));
            toggles.AddRange(upgrade.Rule.Toggles.Where(t => toggles.All(o => o.Key != t.Key)));
            foreach (var modifier in upgrade.Rule.Modifiers)
            {
                var plain = modifier.Condition is null && modifier.Formula is null;
                if (plain && modifier.Kind == ItemModifierKind.ArmorClassBonus)
                {
                    armorClass.Add(new EntityArmorClassPart(upgrade.Label, modifier.Value));
                }
                else if (plain && modifier.Kind == ItemModifierKind.SpeedBonus)
                {
                    var mode = modifier.Target ?? EntityMerge.Walk;
                    if (speed.TryGetValue(mode, out var feet))
                    {
                        speed[mode] = Math.Max(0, feet + modifier.Value);
                    }
                }
                else
                {
                    modifiers.Add(new EntityLabelledModifier(upgrade.Label, modifier));
                }
            }
        }

        var on = toggles.Where(t => togglesOn.Contains(t.Key, StringComparer.Ordinal)).ToList();
        foreach (var toggle in on)
        {
            size = toggle.Size ?? size;
            Copy(toggle.Speed, speed);
        }

        return rule with
        {
            StatBlock = stat with
            {
                Size = size,
                Speed = speed,
                Abilities = abilities,
                Senses = senses,
                Attacks = attacks,
                DamageResistances = resistances,
            },
            Seats = seats,
            Slots = slots,
            Upgrades = upgrades,
            Toggles = toggles,
            TogglesOn = [.. on.Select(t => t.Key)],
            UpgradeModifiers = modifiers,
            ArmorClassParts = armorClass,
        };
    }

    private static void Copy(IReadOnlyDictionary<string, int>? from, Dictionary<string, int> into)
    {
        foreach (var (key, value) in from ?? new Dictionary<string, int>())
        {
            into[key] = value;
        }
    }
}
