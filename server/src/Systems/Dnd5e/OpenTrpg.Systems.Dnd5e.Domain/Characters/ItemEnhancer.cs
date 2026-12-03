using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record AppliedEnhancement(string Index, string Name, ItemEffects Effects, IReadOnlyList<ItemModifier> Modifiers);

public sealed record EnhancementBonus(string Label, ItemModifier Modifier);

public sealed record EnhancedItem(EffectiveItem Item, IReadOnlyList<EnhancementBonus> Bonuses, IReadOnlyList<AppliedEnhancement> Enhancements)
{
    public static EnhancedItem Plain(EffectiveItem item) => new(item, [], []);
}

public static partial class ItemEnhancer
{
    public static IReadOnlyList<string> DamageSteps { get; } = ["1", "1d4", "1d6", "1d8", "1d10", "1d12", "2d8", "2d10", "2d12"];

    public static EnhancedItem Apply(EffectiveItem item, IReadOnlyList<AppliedEnhancement> enhancements)
    {
        ArgumentNullException.ThrowIfNull(item);
        ArgumentNullException.ThrowIfNull(enhancements);
        var applicable = enhancements.Where(e => e.Effects.AppliesToItem(item)).ToList();
        if (applicable.Count == 0)
        {
            return EnhancedItem.Plain(item);
        }

        var rules = item.Dnd5e;
        var properties = rules.Properties.ToList();
        foreach (var property in applicable.SelectMany(e => e.Effects.AddProperties))
        {
            if (!properties.Contains(property, StringComparer.OrdinalIgnoreCase))
            {
                properties.Add(property);
            }
        }

        var steps = applicable.Sum(e => e.Effects.DamageStep);
        var damageType = applicable.Select(e => e.Effects.DamageType).LastOrDefault(t => t is not null);
        var changed = item.WithDnd5e(rules with
        {
            Properties = properties,
            DamageDice = StepDamage(rules.DamageDice, steps),
            VersatileDice = StepDamage(rules.VersatileDice, steps),
            DamageType = damageType ?? rules.DamageType,
        });

        var bonuses = new List<EnhancementBonus>();
        foreach (var enhancement in applicable)
        {
            var label = $"{enhancement.Name} ({item.Name})";
            void Add(ItemModifierKind kind, int value)
            {
                if (value != 0)
                {
                    bonuses.Add(new EnhancementBonus(label, new ItemModifier(kind, null, value)));
                }
            }

            Add(ItemModifierKind.AttackBonus, enhancement.Effects.AttackBonus);
            Add(ItemModifierKind.DamageBonus, enhancement.Effects.DamageBonus);
            Add(ItemModifierKind.ArmorClassBonus, enhancement.Effects.ArmorClassBonus);
            bonuses.AddRange(enhancement.Modifiers.Where(m => ItemModifier.IsItemKind(m.Kind)).Select(m => new EnhancementBonus(label, m)));
        }

        return new EnhancedItem(changed, bonuses, applicable);
    }

    public static string? StepDamage(string? dice, int steps)
    {
        if (string.IsNullOrWhiteSpace(dice) || steps == 0)
        {
            return dice;
        }

        var normalized = DiceSpaces().Replace(dice, string.Empty).ToLowerInvariant();
        var index = normalized == "2d6" ? 5 : DamageSteps.ToList().IndexOf(normalized);
        return index < 0 ? dice : DamageSteps[Math.Clamp(index + steps, 0, DamageSteps.Count - 1)];
    }

    [GeneratedRegex(@"\s+")]
    private static partial Regex DiceSpaces();
}

public sealed record ItemEnhancementGrant(FeatureDefinition Feature, ItemEnhancementRule Rule, int ClassLevel)
{
    public SheetVariables? Variables { get; init; }

    public int MaxPerItem => Rule.MaxPerItemAt((Variables ?? new SheetVariables { CharacterLevel = ClassLevel }) with { OwnerLevel = ClassLevel });
}

public static class ItemEnhancementGrants
{
    public static ItemEnhancementGrant? Find(Dnd5eCharacter character, IEnumerable<FeatureDefinition> features)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(features);
        return features
            .Select(f => (Feature: f, Rule: f.ItemEnhancement, Owner: character.Classes.FirstOrDefault(c => c.ClassIndex == f.ClassIndex && (f.SubclassIndex is null || c.SubclassIndex == f.SubclassIndex))))
            .Where(f => f.Rule is not null && f.Owner is not null && f.Feature.Level <= f.Owner.Level)
            .OrderByDescending(f => f.Feature.Level)
            .ThenBy(f => f.Feature.Index, StringComparer.Ordinal)
            .Select(f => new ItemEnhancementGrant(f.Feature, f.Rule!, f.Owner!.Level) { Variables = SheetVariables.FromCharacter(character) })
            .FirstOrDefault();
    }
}
