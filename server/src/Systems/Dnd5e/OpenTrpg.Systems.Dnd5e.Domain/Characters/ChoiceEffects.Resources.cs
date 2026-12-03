using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial record ChoiceEffects
{
    public static IReadOnlyList<ChoiceResourceEffect> ClassResources(
        Dnd5eCharacter character,
        Func<string, ClassDefinition?> findClass,
        Func<ClassDefinition, string>? className = null)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(findClass);
        className ??= d => d.Name;
        return character.Classes
            .Select(c => findClass(c.ClassIndex))
            .OfType<ClassDefinition>()
            .SelectMany(d => d.Resources.Select(r => new ChoiceResourceEffect(d.Index, r) { Label = className(d) }))
            .ToList();
    }

    public static IReadOnlyList<ChoiceResourceEffect> EnhancementResources(
        Dnd5eCharacter character,
        Func<string, OptionDefinition?> findOption,
        Func<OptionDefinition, string>? optionName = null)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(findOption);
        optionName ??= o => o.Name;
        var items = character.Items.Select(i => i.Id).ToHashSet();
        return character.ItemEnhancements
            .Where(e => items.Contains(e.Key))
            .OrderBy(e => e.Key)
            .SelectMany(e => e.Value.Select(findOption).OfType<OptionDefinition>().Select(o => (ItemId: e.Key, Option: o)))
            .Where(e => e.Option.ItemEffects?.Uses is not null)
            .Select(e =>
            {
                var uses = e.Option.ItemEffects!.Uses!;
                var key = $"{ResourceSourceKinds.ItemEnhancement}.{e.ItemId:N}.{e.Option.Index}";
                var name = e.Option.Name.Length > CharacterResource.NameMaxLength ? e.Option.Name[..CharacterResource.NameMaxLength] : e.Option.Name;
                return new ChoiceResourceEffect(null, new OptionResource(
                    key.Length > Dnd5eCharacter.IndexMaxLength ? key[..Dnd5eCharacter.IndexMaxLength] : key,
                    name,
                    Math.Min(uses.Max, CharacterResource.MaxUses).ToString(System.Globalization.CultureInfo.InvariantCulture),
                    uses.Recharge)
                {
                    RechargeText = uses.RechargeText,
                    Regain = uses.Regain,
                    Localized = LocalizedText.Merge(JsonNode.Parse(e.Option.LocalizedJson) as JsonObject, uses.Localized),
                    TextSource = e.Option.Source,
                })
                {
                    Label = optionName(e.Option),
                    SourceKind = ResourceSourceKinds.ItemEnhancement,
                    SourceIndex = e.Option.Index,
                };
            })
            .ToList();
    }

    private static bool Owns(CharacterClassLevel entry, FeatureDefinition feature) =>
        entry.ClassIndex == feature.ClassIndex && (feature.SubclassIndex is null || entry.SubclassIndex == feature.SubclassIndex);

    public static IReadOnlyList<ChoiceResourceEffect> FeatureResources(Dnd5eCharacter character, IEnumerable<FeatureDefinition> features)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(features);
        return features
            .Select(f => (Feature: f, Owner: character.Classes.FirstOrDefault(c => Owns(c, f))))
            .Where(f => f.Owner is not null && f.Feature.Level <= f.Owner.Level && f.Feature.Resource is not null)
            .OrderBy(f => f.Feature.Level)
            .ThenBy(f => f.Feature.Index, StringComparer.Ordinal)
            .Select(f => new ChoiceResourceEffect(f.Owner!.ClassIndex, f.Feature.Resource!)
            {
                Label = Label(f.Feature.Name, f.Feature.Level),
                SourceKind = ResourceSourceKinds.Feature,
                SourceIndex = f.Feature.Index,
            })
            .ToList();
    }

    public static IReadOnlyList<FeatureModifier> FeatureModifiers(Dnd5eCharacter character, IEnumerable<FeatureDefinition> features)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(features);
        return ReachedFeatures(character, features)
            .SelectMany(f => f.Modifiers.Select(m => FeatureModifier.From(Label(f.Name, f.Level), m, f.ClassIndex, f.Index)))
            .ToList();
    }

    public static IReadOnlyList<TriggerEffect> FeatureTriggers(Dnd5eCharacter character, IEnumerable<FeatureDefinition> features)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(features);
        return ReachedFeatures(character, features)
            .SelectMany(f => f.Triggers.Select(t => new TriggerEffect(Label(f.Name, f.Level), f.ClassIndex, t)))
            .ToList();
    }

    public static IReadOnlyList<GrantEffect> SubclassLevelGrants(Dnd5eCharacter character, IEnumerable<SubclassLevel> levels, Func<string, string?> subclassName)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(levels);
        ArgumentNullException.ThrowIfNull(subclassName);
        return levels
            .Where(l => l.Grants.HasSheetEffects && character.Classes.Any(c => c.SubclassIndex == l.SubclassIndex && l.Level <= c.Level))
            .OrderBy(l => l.Level)
            .Select(l => new GrantEffect(Label(subclassName(l.SubclassIndex) ?? l.SubclassIndex, l.Level), BreakdownSources.Class, l.Grants))
            .ToList();
    }

    private static IEnumerable<FeatureDefinition> ReachedFeatures(Dnd5eCharacter character, IEnumerable<FeatureDefinition> features) =>
        features
            .Where(f => character.Classes.Any(c => Owns(c, f) && f.Level <= c.Level))
            .OrderBy(f => f.Level)
            .ThenBy(f => f.Index, StringComparer.Ordinal);

    public static IEnumerable<string> OptionIndexes(Dnd5eCharacter character)
    {
        ArgumentNullException.ThrowIfNull(character);
        return character.ActivePicks()
            .Where(p => p.SetId is not null)
            .Select(p => p.Item.Index)
            .Concat(character.Choices.Select(c => c.Selection.Feat?.Index).OfType<string>());
    }
}
