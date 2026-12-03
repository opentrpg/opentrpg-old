using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record CompanionGrant(FeatureDefinition Feature, CompanionRule Rule, int ClassLevel)
{
    public string ClassIndex => Feature.ClassIndex;
}

public static class CompanionGrants
{
    public static CompanionGrant? Find(Dnd5eCharacter character, IEnumerable<FeatureDefinition> features)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(features);
        return features
            .Select(f => (Feature: f, Rule: f.Companion, Owner: character.Classes.FirstOrDefault(c => c.ClassIndex == f.ClassIndex && (f.SubclassIndex is null || c.SubclassIndex == f.SubclassIndex))))
            .Where(f => f.Rule is not null && f.Owner is not null && f.Feature.Level <= f.Owner.Level)
            .OrderByDescending(f => f.Feature.Level)
            .ThenBy(f => f.Feature.Index, StringComparer.Ordinal)
            .Select(f => new CompanionGrant(f.Feature, f.Rule!, f.Owner!.Level))
            .FirstOrDefault();
    }

    public static string SharedKey(string featureIndex, string key)
    {
        var full = $"{ResourceSourceKinds.Companion}.{featureIndex}.{key}";
        return full.Length > Dnd5eCharacter.IndexMaxLength ? full[..Dnd5eCharacter.IndexMaxLength] : full;
    }

    public static IReadOnlyList<ChoiceResourceEffect> SharedResources(CompanionGrant? grant) =>
        grant is null
            ? []
            : [.. grant.Rule.SharedPerRound.Select(c => new ChoiceResourceEffect(grant.ClassIndex, new OptionResource(
                SharedKey(grant.Feature.Index, c.Key),
                c.Label.Length > CharacterResource.NameMaxLength ? c.Label[..CharacterResource.NameMaxLength] : c.Label,
                c.Count.ToString(System.Globalization.CultureInfo.InvariantCulture),
                RechargeKind.RoundStart)
            {
                Localized = LocalizedText.Rename(c.Localized, "label", "name"),
                TextSource = grant.Rule.TextSource,
            })
            {
                Label = ChoiceEffects.Label(grant.Feature.Name, grant.Feature.Level),
                SourceKind = ResourceSourceKinds.Companion,
                SourceIndex = grant.Feature.Index,
            })];
}
