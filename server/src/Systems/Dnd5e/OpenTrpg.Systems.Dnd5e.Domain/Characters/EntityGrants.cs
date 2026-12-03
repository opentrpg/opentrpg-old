using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record EntityGrant(string SourceIndex, EntityRule Rule, int OwnerLevel);

public static class EntityGrants
{
    public static IReadOnlyList<EntityGrant> Find(Dnd5eCharacter character, IEnumerable<FeatureDefinition> features, IEnumerable<OptionDefinition> options)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(features);
        ArgumentNullException.ThrowIfNull(options);
        var fromFeatures = features
            .Select(f => (Feature: f, Rule: f.Entity, Owner: character.Classes.FirstOrDefault(c => c.ClassIndex == f.ClassIndex && (f.SubclassIndex is null || c.SubclassIndex == f.SubclassIndex))))
            .Where(f => f.Rule is not null && f.Owner is not null && f.Feature.Level <= f.Owner.Level)
            .OrderByDescending(f => f.Feature.Level)
            .ThenBy(f => f.Feature.Index, StringComparer.Ordinal)
            .Select(f => new EntityGrant(f.Feature.Index, f.Rule!, f.Owner!.Level));
        var held = ChoiceEffects.OptionIndexes(character).ToHashSet(StringComparer.Ordinal);
        var fromOptions = options
            .Where(o => held.Contains(o.Index))
            .OrderBy(o => o.Index, StringComparer.Ordinal)
            .Select(o => (Option: o, Rule: o.Entity))
            .Where(o => o.Rule is not null)
            .Select(o => new EntityGrant(o.Option.Index, o.Rule!, character.TotalLevel));
        return [.. fromFeatures.Concat(fromOptions).DistinctBy(g => g.Rule.Key, StringComparer.Ordinal)];
    }
}
