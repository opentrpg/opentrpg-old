using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record EntityAttackLine(string Name, string? Range, IReadOnlyList<EntityDamageRule> Damage)
{
    public int? FixedBonus { get; init; }
}

public sealed record EntityBlock(string Name)
{
    public int? ArmorClass { get; init; }

    public IReadOnlyList<BreakdownPart> ArmorClassParts { get; init; } = [];

    public string? Size { get; init; }

    public IReadOnlyDictionary<string, int> Speeds { get; init; } = new Dictionary<string, int>();

    public IReadOnlyDictionary<string, int> Abilities { get; init; } = new Dictionary<string, int>();

    public IReadOnlyDictionary<string, int> SavingThrows { get; init; } = new Dictionary<string, int>();

    public IReadOnlyDictionary<string, int> Skills { get; init; } = new Dictionary<string, int>();

    public IReadOnlyList<string> DamageResistances { get; init; } = [];

    public IReadOnlyList<string> DamageImmunities { get; init; } = [];

    public IReadOnlyList<string> ConditionImmunities { get; init; } = [];

    public IReadOnlyList<EntityAttackLine> Attacks { get; init; } = [];

    public string Label => EntityMerge.Label(Name);

    public int? Save(string ability) =>
        SavingThrows.TryGetValue(ability, out var save) ? save
        : Abilities.TryGetValue(ability, out var score) ? Rules.AbilityRules.Modifier(score)
        : null;

    public int? Skill(string index, string ability) =>
        Skills.TryGetValue(index, out var skill) ? skill
        : Abilities.TryGetValue(ability, out var score) ? Rules.AbilityRules.Modifier(score)
        : null;
}

public static partial class EntityMerge
{
    public static string Label(string name) => string.Format(Strings.SheetEntityInside, name);

    public static SheetInput Suspend(SheetInput input, EntityInside inside, string entityName)
    {
        ArgumentNullException.ThrowIfNull(input);
        ArgumentNullException.ThrowIfNull(inside);
        var suspend = inside.Suspend;
        var kinds = suspend.ModifierKinds
            .Select(k => Enum.TryParse<ItemModifierKind>(k, ignoreCase: true, out var kind) ? kind : (ItemModifierKind?)null)
            .OfType<ItemModifierKind>()
            .ToHashSet();
        var choices = input.Choices ?? ChoiceEffects.None;
        var label = Label(entityName);
        var modifiers = choices.Modifiers
            .Where(m => !kinds.Contains(m.Kind) && !(m.SourceIndex is { } source && suspend.Features.Contains(source, StringComparer.Ordinal)))
            .Concat(inside.Modifiers.Select(m => FeatureModifier.From(label, m, null)))
            .Concat(inside.Upgrades.Select(m => FeatureModifier.From(m.Label, m.Modifier, null)))
            .ToList();
        var gear = input.Gear ?? EquippedGear.None;
        var kept = gear.Modifiers.Where(m => !kinds.Contains(m.Modifier.Kind)).ToList();
        gear = suspend.Armor ? EquippedGear.None with { Modifiers = kept } : gear with { Modifiers = kept };
        return input with { Choices = choices with { Modifiers = modifiers }, Gear = gear };
    }
}
