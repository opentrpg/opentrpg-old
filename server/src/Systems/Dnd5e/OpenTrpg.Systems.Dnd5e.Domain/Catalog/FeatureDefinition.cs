using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class FeatureDefinition
{
    public required string Index { get; init; }

    private string _name = string.Empty;

    public required string Name { get => _name; init => _name = value; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public required string ClassIndex { get; init; }

    public string? SubclassIndex { get; init; }

    public int Level { get; init; }

    public IReadOnlyList<string> Description { get; init; } = [];

    public string? Trigger { get; init; }

    public string? Sound { get; init; }

    public string? ResourceJson { get; init; }

    public OptionResource? Resource => LevelChoiceJson.ParseResource(ResourceJson, Source);

    public string? CompanionJson { get; init; }

    public CompanionRule? Companion => CompanionRule.Parse(CompanionJson) is { } companion ? companion with { TextSource = Source } : null;

    public string? ModifiersJson { get; init; }

    public IReadOnlyList<ChoiceModifier> Modifiers => LevelChoiceJson.ParseModifiers(ModifiersJson);

    public string? TriggersJson { get; init; }

    public IReadOnlyList<TriggerRule> Triggers => TriggerRule.ParseList(TriggersJson);

    public string? CountersJson { get; init; }

    public CounterSet Counters => CounterSet.Parse(CountersJson, Source);

    public string? ItemEnhancementJson { get; init; }

    public ItemEnhancementRule? ItemEnhancement => ItemEnhancementRule.Parse(ItemEnhancementJson);

    public string? EntityJson { get; init; }

    public EntityRule? Entity => EntityRuleJson.Parse(EntityJson) is { } entity ? entity with { TextSource = Source } : null;

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;

    public string? ProvenanceJson { get; init; }

    public FeatureDefinition Named(string name)
    {
        if (name == Name)
        {
            return this;
        }

        var copy = (FeatureDefinition)MemberwiseClone();
        copy._name = name;
        return copy;
    }
}
