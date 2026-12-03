using OpenTrpg.Core.Domain.Catalog;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Infrastructure.Persistence.Repositories;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Repositories;

internal sealed partial class CatalogRepository
{
    public async Task<(IReadOnlyList<ItemTemplate> Items, int Total)> SearchSrdItemsAsync(ItemFilter filter, int skip, int take, CancellationToken cancellationToken = default)
    {
        var query = scope.Current is { } current
            ? db.ItemTemplates.AsNoTracking().Where(x => x.CampaignId == null).WhereInScope(current)
            : db.ItemTemplates.AsNoTracking().Where(x => x.CampaignId == null).WhereListed(db);
        if (filter.Search is { } search)
        {
            var also = filter.SearchIndexes ?? [];
            var localized = search.Length >= ItemFilter.LocalizedSearchMinLength;
            query = query.Where(x => x.Name.ToLower().Contains(search)
                || (localized && x.LocalizedNamesJson != null && x.LocalizedNamesJson.ToLower().Contains(search))
                || (x.Index != null && also.Contains(x.Index)));
        }

        if (filter.Category is { } category)
        {
            query = query.Where(x => x.Category == category);
        }

        if (filter.Rarity is { } rarity)
        {
            query = query.Where(x => x.Rarity == rarity);
        }

        if (filter.Categories is { Count: > 0 } categories)
        {
            query = query.Where(x => categories.Contains(x.Category));
        }

        if (filter.Property is { } property && filter.SubcategoryPrefix is { } either && filter.PropertyOrSubcategory)
        {
            var tag = ItemTemplate.TagOf(property);
            query = query.Where(x => x.PropertyTags.Contains(tag) || x.Subcategory.ToLower().StartsWith(either));
        }
        else
        {
            if (filter.SubcategoryPrefix is { } prefix)
            {
                query = query.Where(x => x.Subcategory.ToLower().StartsWith(prefix));
            }

            if (filter.Property is { } only)
            {
                var tag = ItemTemplate.TagOf(only);
                query = query.Where(x => x.PropertyTags.Contains(tag));
            }
        }

        var total = await query.CountAsync(cancellationToken);
        var items = await query.OrderBy(x => x.Name).ThenBy(x => x.Index).Skip(skip).Take(take).ToListAsync(cancellationToken);
        return (items, total);
    }

    public async Task<IReadOnlyList<ConditionDefinition>> ListConditionsAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<ConditionDefinition>().AsNoTracking()).OrderBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<Domain.Rules.OptionalRuleDefinition>> ListOptionalRulesAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<Domain.Rules.OptionalRuleDefinition>().AsNoTracking()).OrderBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<Domain.Rules.AbilityScoreMethodDefinition>> ListAbilityScoreMethodsAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<Domain.Rules.AbilityScoreMethodDefinition>().AsNoTracking()).OrderBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<Domain.Rules.HitPointModeDefinition>> ListHitPointModesAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<Domain.Rules.HitPointModeDefinition>().AsNoTracking()).OrderBy(x => x.Kind).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<Domain.Rules.NpcNameTable>> ListNpcNameTablesAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<Domain.Rules.NpcNameTable>().AsNoTracking()).OrderBy(x => x.Index).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<SkillDefinition>> ListSkillsAsync(CancellationToken cancellationToken = default) =>
        await db.Set<SkillDefinition>().AsNoTracking().OrderBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<BackgroundDefinition>> ListBackgroundsAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<BackgroundDefinition>().AsNoTracking()).OrderBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<ClassDefinition>> ListClassesByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default) =>
        indexes.Count == 0 ? [] : await db.Set<ClassDefinition>().AsNoTracking().Where(x => indexes.Contains(x.Index)).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<ClassLevel>> ListClassLevelsByClassAsync(IReadOnlyCollection<string> classIndexes, CancellationToken cancellationToken = default) =>
        classIndexes.Count == 0
            ? []
            : await db.Set<ClassLevel>().AsNoTracking()
                .Where(x => classIndexes.Contains(x.ClassIndex))
                .OrderBy(x => x.ClassIndex)
                .ThenBy(x => x.Level)
                .ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<SubclassDefinition>> ListSubclassesByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default) =>
        indexes.Count == 0 ? [] : await db.Set<SubclassDefinition>().AsNoTracking().Where(x => indexes.Contains(x.Index)).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<SubclassDefinition>> ListSubclassesWithExpandedSpellsAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<SubclassDefinition>().AsNoTracking())
            .Where(x => x.ExpandedSpellListJson != null)
            .OrderBy(x => x.Name)
            .ThenBy(x => x.Index)
            .ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<RaceDefinition>> ListRacesByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default) =>
        indexes.Count == 0 ? [] : await db.Set<RaceDefinition>().AsNoTracking().Where(x => indexes.Contains(x.Index)).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<SubraceDefinition>> ListSubracesByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default) =>
        indexes.Count == 0 ? [] : await db.Set<SubraceDefinition>().AsNoTracking().Where(x => indexes.Contains(x.Index)).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<BackgroundDefinition>> ListBackgroundsByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default) =>
        indexes.Count == 0 ? [] : await db.Set<BackgroundDefinition>().AsNoTracking().Where(x => indexes.Contains(x.Index)).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<SpellDefinition>> ListSpellsByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default) =>
        indexes.Count == 0 ? [] : await WithTagsAsync(await db.Set<SpellDefinition>().AsNoTracking().Where(x => indexes.Contains(x.Index)).ToListAsync(cancellationToken), cancellationToken);

    public async Task<IReadOnlyList<FeatureDefinition>> ListFeaturesByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default) =>
        indexes.Count == 0 ? [] : await db.Set<FeatureDefinition>().AsNoTracking().Where(x => indexes.Contains(x.Index)).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<TraitDefinition>> ListTraitResourcesAsync(CancellationToken cancellationToken = default) =>
        await db.Set<TraitDefinition>().AsNoTracking().Where(x => x.ResourceJson != null).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<FeatureDefinition>> ListFeatureEffectsAsync(IReadOnlyCollection<string> classIndexes, IReadOnlyCollection<string> subclassIndexes, CancellationToken cancellationToken = default) =>
        classIndexes.Count == 0 && subclassIndexes.Count == 0
            ? []
            : await db.Set<FeatureDefinition>().AsNoTracking()
                .Where(x => (x.SubclassIndex != null ? subclassIndexes.Contains(x.SubclassIndex) : classIndexes.Contains(x.ClassIndex))
                    && (x.ResourceJson != null || x.CompanionJson != null || x.ModifiersJson != null || x.ItemEnhancementJson != null))
                .ToListAsync(cancellationToken);
}
