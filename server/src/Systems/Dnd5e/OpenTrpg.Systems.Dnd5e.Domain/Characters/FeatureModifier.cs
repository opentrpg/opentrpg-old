using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record FeatureModifier(string Label, ItemModifierKind Kind, string? Target, int Value, Condition? Condition)
{
    public string? Formula { get; init; }

    public ScaledTable<int>? ValueTable { get; init; }

    public string? ClassIndex { get; init; }

    public IReadOnlyList<BreakdownPart>? Parts { get; init; }

    public IReadOnlyList<string> Abilities { get; init; } = [];

    public bool AllowShield { get; init; } = true;

    public MartialArtsRule? MartialArts { get; init; }

    public IReadOnlyList<string> Tags { get; init; } = [];

    public string? SourceIndex { get; init; }

    public string? PartKey { get; init; }

    public IReadOnlyList<BreakdownPart> ValueParts =>
        Condition is null
            ? Parts ?? [new BreakdownPart(BreakdownSources.Feature, Label, Value)]
            : [.. (Parts ?? [new BreakdownPart(BreakdownSources.Feature, Label, Value)]).Select(p => p with { Condition = ConditionText.Describe(Condition) })];

    public static FeatureModifier From(string label, ChoiceModifier modifier, string? classIndex, string? sourceIndex = null)
    {
        ArgumentNullException.ThrowIfNull(modifier);
        return new FeatureModifier(label, modifier.Kind, modifier.Target, modifier.Value, modifier.Condition)
        {
            Formula = modifier.Formula,
            ValueTable = modifier.ValueTable,
            ClassIndex = classIndex,
            Abilities = modifier.Abilities,
            AllowShield = modifier.AllowShield,
            MartialArts = modifier.MartialArts,
            Tags = modifier.Tags,
            SourceIndex = sourceIndex,
        };
    }
}

public sealed record GrantEffect(string Label, string Source, OptionGrants Grants)
{
    public IReadOnlyList<string> RemovedSavingThrows { get; init; } = [];
}

public sealed record TriggerEffect(string Label, string? ClassIndex, TriggerRule Rule);

public sealed record CounterEffect(string Label, string? ClassIndex, CounterRule Rule);

public sealed record CounterSourceEffect(string Label, CounterSourceRule Rule);

public sealed record CounterActionEffect(string Label, string? ClassIndex, CounterActionRule Rule);

public sealed record GrantedSpellcasting(string Key, string Name, string Ability);

public sealed record ChosenResistance(string Label, string DamageType);

public sealed record AbilityIncreaseEffect(string Label, string Ability, int Amount, string Source = BreakdownSources.Feature)
{
    public string? Key { get; init; }
}

public sealed record ChoiceResourceEffect(string? ClassIndex, OptionResource Resource)
{
    public string? Label { get; init; }

    public string? SourceKind { get; init; }

    public string? SourceIndex { get; init; }

    public string? SourceDescription { get; init; }
}
