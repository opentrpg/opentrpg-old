using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;


public sealed class OptionSetDefinition
{
    public required string SetId { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string? ProvenanceJson { get; init; }
}

public sealed class OptionDefinition
{
    public required string Index { get; init; }

    public required string SetId { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public IReadOnlyList<string> Description { get; init; } = [];

    public string? Trigger { get; init; }

    public string? Sound { get; init; }

    public string? PrerequisitesText { get; init; }

    public string? PrerequisitesJson { get; init; }

    public string ModifiersJson { get; init; } = "[]";

    public string? AbilityIncreaseJson { get; init; }

    public string? GrantsJson { get; init; }

    public string? ResourceJson { get; init; }

    public string? CostJson { get; init; }

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string? ProvenanceJson { get; init; }

    public const int CategoryMaxLength = 40;

    public string? Category { get; init; }

    public string? Parent { get; init; }

    public bool CreationOnly { get; init; }

    public bool Starter { get; init; }

    public bool Repeatable { get; init; }

    public string? ItemEffectsJson { get; init; }

    public ItemEffects? ItemEffects => Catalog.ItemEffects.Parse(ItemEffectsJson);

    public string? EntityJson { get; init; }

    public EntityRule? Entity => EntityRuleJson.Parse(EntityJson) is { } entity ? entity with { TextSource = Source } : null;

    public string? EntityUpgradeJson { get; init; }

    public EntityUpgradeRule? EntityUpgrade => EntityUpgradeRule.Parse(EntityUpgradeJson) is { } upgrade ? upgrade with { TextSource = Source } : null;

    public OptionPrerequisites Prerequisites => LevelChoiceJson.ParsePrerequisites(PrerequisitesJson);

    public IReadOnlyList<ChoiceModifier> Modifiers => LevelChoiceJson.ParseModifiers(ModifiersJson);

    public string? TriggersJson { get; init; }

    public IReadOnlyList<TriggerRule> Triggers => TriggerRule.ParseList(TriggersJson);

    public string? CountersJson { get; init; }

    public CounterSet Counters => CounterSet.Parse(CountersJson, Source);

    public AbilityIncrease? AbilityIncrease => LevelChoiceJson.ParseAbilityIncrease(AbilityIncreaseJson);

    public OptionGrants Grants => LevelChoiceJson.ParseGrants(GrantsJson);

    public OptionResource? Resource => LevelChoiceJson.ParseResource(ResourceJson, Source);

    public OptionCost? Cost => LevelChoiceJson.ParseCost(CostJson);

    public string? ChoicesJson { get; init; }

    public string? LevelChoicesJson { get; init; }

    public IReadOnlyList<OptionChoiceRule> Choices => OptionChoiceRule.ParseList(ChoicesJson);

    public IReadOnlyList<OptionChoiceRule> LevelChoices => OptionChoiceRule.ParseList(LevelChoicesJson);
}

public static class OptionSets
{
    public const string Feats = "feats";

    public const string FightingStyles = "fighting-styles";

    public const string PactBoons = "pact-boons";
}
