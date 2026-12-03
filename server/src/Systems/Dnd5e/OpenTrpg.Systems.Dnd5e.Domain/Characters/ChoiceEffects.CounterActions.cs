using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial record ChoiceEffects
{
    public static IReadOnlyList<CounterActionEffect> FeatureCounterActions(Dnd5eCharacter character, IEnumerable<FeatureDefinition> features)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(features);
        return [.. ReachedFeatures(character, features).SelectMany(f => f.Counters.Actions.Select(a => new CounterActionEffect(Label(f.Name, f.Level), f.ClassIndex, a)))];
    }

    public IReadOnlyList<CounterActionEffect> DistinctCounterActions => [.. CounterActions.DistinctBy(a => a.Rule.Key, StringComparer.Ordinal)];

    public ChoiceEffects WithCounterActionUses()
    {
        var resources = DistinctCounterActions
            .Where(a => a.Rule.Uses is not null)
            .Select(a =>
            {
                var uses = a.Rule.Uses!;
                var name = a.Rule.Name.Length > CharacterResource.NameMaxLength ? a.Rule.Name[..CharacterResource.NameMaxLength] : a.Rule.Name;
                return new ChoiceResourceEffect(a.ClassIndex, new OptionResource(a.Rule.ResourceKey, name, uses.Max, uses.Recharge)
                {
                    RechargeText = uses.RechargeText,
                    Regain = uses.Regain,
                    Localized = LocalizedText.Merge(a.Rule.Localized, uses.Localized),
                    TextSource = a.Rule.TextSource,
                })
                {
                    Label = a.Label,
                    SourceKind = ResourceSourceKinds.CounterAction,
                    SourceIndex = a.Rule.Key,
                };
            })
            .ToList();
        return resources.Count == 0 ? this : this with { Resources = [.. Resources, .. resources] };
    }
}
