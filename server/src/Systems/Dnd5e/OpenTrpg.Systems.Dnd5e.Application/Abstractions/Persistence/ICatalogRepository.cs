using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

public interface ICatalogRepository
{
    Task<IReadOnlyList<ClassDefinition>> ListClassesAsync(CancellationToken cancellationToken = default);

    Task<ClassDefinition?> GetClassAsync(string index, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ClassLevel>> ListClassLevelsAsync(string classIndex, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<SubclassDefinition>> ListSubclassesAsync(string classIndex, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<SubclassLevel>> ListSubclassLevelsAsync(IReadOnlyCollection<string> subclassIndexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<FeatureDefinition>> ListFeaturesByClassAsync(string classIndex, CancellationToken cancellationToken = default);

    Task<FeatureDefinition?> GetFeatureAsync(string index, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RaceDefinition>> ListRacesAsync(CancellationToken cancellationToken = default);

    Task<RaceDefinition?> GetRaceAsync(string index, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<SubraceDefinition>> ListSubracesAsync(string raceIndex, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<SubraceDefinition>> ListAllSubracesAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RaceExtensionDefinition>> ListRaceExtensionsAsync(IReadOnlyCollection<string> raceIndexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<TraitDefinition>> ListTraitsAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default);

    Task<(IReadOnlyList<SpellDefinition> Items, int Total)> SearchSpellsAsync(SpellFilter filter, int skip, int take, CancellationToken cancellationToken = default);

    Task<SpellDefinition?> GetSpellAsync(string index, CancellationToken cancellationToken = default);

    Task<(IReadOnlyList<ItemTemplate> Items, int Total)> SearchSrdItemsAsync(ItemFilter filter, int skip, int take, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ConditionDefinition>> ListConditionsAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<Domain.Rules.OptionalRuleDefinition>> ListOptionalRulesAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<Domain.Rules.AbilityScoreMethodDefinition>> ListAbilityScoreMethodsAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<Domain.Rules.HitPointModeDefinition>> ListHitPointModesAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<Domain.Rules.NpcNameTable>> ListNpcNameTablesAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<SkillDefinition>> ListSkillsAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<BackgroundDefinition>> ListBackgroundsAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ClassDefinition>> ListClassesByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ClassLevel>> ListClassLevelsByClassAsync(IReadOnlyCollection<string> classIndexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<SubclassDefinition>> ListSubclassesByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<SubclassDefinition>> ListSubclassesWithExpandedSpellsAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RaceDefinition>> ListRacesByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<SubraceDefinition>> ListSubracesByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<BackgroundDefinition>> ListBackgroundsByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<SpellDefinition>> ListSpellsByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<FeatureDefinition>> ListFeaturesByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<TraitDefinition>> ListTraitResourcesAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<FeatureDefinition>> ListFeatureEffectsAsync(IReadOnlyCollection<string> classIndexes, IReadOnlyCollection<string> subclassIndexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<SpellDefinition>> ListAllSpellsAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<LevelChoiceRule>> ListLevelChoiceRulesAsync(string classIndex, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<OptionSetDefinition>> ListOptionSetsAsync(IReadOnlyCollection<string> setIds, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<OptionDefinition>> ListOptionsBySetAsync(IReadOnlyCollection<string> setIds, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<OptionDefinition>> ListOptionsByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ItemTemplate>> ListCatalogItemsByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default);

    Task<IReadOnlySet<string>> ListPackElementIndexesAsync(string packId, string type, CancellationToken cancellationToken = default);

    Task<EquipmentCategory?> GetEquipmentCategoryAsync(string index, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<EquipmentCategory>> ListEquipmentCategoriesByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<TrinketEntry>> ListTrinketsAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RollTable>> ListRollTablesAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RuleDefinition>> ListRulesAsync(CancellationToken cancellationToken = default);

    Task<RuleDefinition?> GetRuleAsync(string index, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ReferenceEntry>> ListReferenceEntriesAsync(string kind, CancellationToken cancellationToken = default);

    Task<OptionDefinition?> GetOptionAsync(string index, CancellationToken cancellationToken = default);

    Task<IReadOnlyDictionary<string, CatalogLinkName>> ListLinkNamesAsync(string type, IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default);
}
