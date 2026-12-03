using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed record TranslationType(string Name, Type Model, Type Entity, string Key = "Index")
{
    public IReadOnlyList<string> Search { get; init; } = [];
}

internal static class TranslationTypes
{
    public static readonly IReadOnlyList<TranslationType> All =
    [
        new("abilityScoreMethods", typeof(PackAbilityScoreMethodJson), typeof(AbilityScoreMethodDefinition)),
        new("backgrounds", typeof(PackBackgroundJson), typeof(BackgroundDefinition)),
        new("classes", typeof(PackClassJson), typeof(ClassDefinition)),
        new("conditions", typeof(PackConditionDefinitionJson), typeof(ConditionDefinition)),
        new("creatures", typeof(PackCreatureJson), typeof(CreatureDefinition)) { Search = CreatureDefinition.SearchFields },
        new("feats", typeof(PackFeatJson), typeof(OptionDefinition)),
        new("features", typeof(PackFeatureJson), typeof(FeatureDefinition)),
        new("hitPointModes", typeof(PackHitPointModeJson), typeof(HitPointModeDefinition)),
        new("items", typeof(PackItemJson), typeof(ItemTemplate)) { Search = ItemTemplate.SearchFields },
        new("optionalRules", typeof(PackOptionalRuleJson), typeof(OptionalRuleDefinition)),
        new("options", typeof(PackOptionJson), typeof(OptionDefinition)),
        new("optionSets", typeof(PackOptionSetJson), typeof(OptionSetDefinition), "SetId"),
        new("races", typeof(PackRaceJson), typeof(RaceDefinition)),
        new("reference", typeof(PackReferenceEntryJson), typeof(ReferenceEntry)),
        new("rollTables", typeof(PackRollTableJson), typeof(RollTable), "Key"),
        new("rules", typeof(PackRuleJson), typeof(RuleDefinition)) { Search = RuleDefinition.SearchFields },
        new("spells", typeof(PackSpellJson), typeof(SpellDefinition)) { Search = SpellDefinition.SearchFields },
        new("subclasses", typeof(PackSubclassJson), typeof(SubclassDefinition)),
        new("subraces", typeof(PackSubraceJson), typeof(SubraceDefinition)),
        new("traits", typeof(PackSharedTraitJson), typeof(TraitDefinition)),
    ];

    public static string Names => string.Join(", ", All.Select(t => t.Name));

    public static TranslationType? Find(string name) => All.FirstOrDefault(t => t.Name == name);
}

internal sealed class Dnd5eTranslationEntities : ICatalogTranslationEntities
{
    private static readonly IReadOnlyDictionary<Type, CatalogTranslationEntity> Entities = TranslationTypes.All
        .GroupBy(t => t.Entity)
        .ToDictionary(g => g.Key, g => new CatalogTranslationEntity(g.Select(t => t.Name).ToList(), g.First().Key) { SearchFields = g.First().Search });

    public CatalogTranslationEntity? Find(Type entityType) => Entities.GetValueOrDefault(entityType);
}
