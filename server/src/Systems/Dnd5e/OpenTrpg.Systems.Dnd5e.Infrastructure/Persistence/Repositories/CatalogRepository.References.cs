using OpenTrpg.Core.Domain.Catalog;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Infrastructure.Persistence.Repositories;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Repositories;

internal sealed partial class CatalogRepository
{
    public async Task<IReadOnlyList<SpellDefinition>> ListAllSpellsAsync(CancellationToken cancellationToken = default) =>
        await WithTagsAsync(
            await WithPackSpellListsAsync(
                await Scoped(db.Set<SpellDefinition>().AsNoTracking()).OrderBy(x => x.Level).ThenBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken),
                cancellationToken),
            cancellationToken);

    public async Task<IReadOnlyList<LevelChoiceRule>> ListLevelChoiceRulesAsync(string classIndex, CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<LevelChoiceRule>().AsNoTracking())
            .Where(x => x.ClassIndex == classIndex)
            .OrderBy(x => x.Level)
            .ThenBy(x => x.Id)
            .ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<OptionSetDefinition>> ListOptionSetsAsync(IReadOnlyCollection<string> setIds, CancellationToken cancellationToken = default) =>
        setIds.Count == 0 ? [] : await db.Set<OptionSetDefinition>().AsNoTracking().Where(x => setIds.Contains(x.SetId)).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<OptionDefinition>> ListOptionsBySetAsync(IReadOnlyCollection<string> setIds, CancellationToken cancellationToken = default) =>
        setIds.Count == 0
            ? []
            : await Scoped(db.Set<OptionDefinition>().AsNoTracking()).Where(x => setIds.Contains(x.SetId)).OrderBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<OptionDefinition>> ListOptionsByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default) =>
        indexes.Count == 0 ? [] : await db.Set<OptionDefinition>().AsNoTracking().Where(x => indexes.Contains(x.Index)).ToListAsync(cancellationToken);

    public async Task<IReadOnlySet<string>> ListPackElementIndexesAsync(string packId, string type, CancellationToken cancellationToken = default)
    {
        var json = await db.ContentPacks.AsNoTracking().Where(p => p.Id == packId).Select(p => p.ElementsJson).FirstOrDefaultAsync(cancellationToken);
        return ContentPackElements.Parse(json).TryGetValue(type, out var section) ? section.Keys.ToHashSet(StringComparer.Ordinal) : new HashSet<string>(StringComparer.Ordinal);
    }

    public async Task<IReadOnlyList<ItemTemplate>> ListCatalogItemsByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default) =>
        indexes.Count == 0
            ? []
            : scope.Current is { } current
                ? await db.ItemTemplates.AsNoTracking()
                    .Where(x => x.CampaignId == null && x.Index != null && indexes.Contains(x.Index))
                    .WhereInScope(current)
                    .ToListAsync(cancellationToken)
                : await db.ItemTemplates.AsNoTracking()
                    .Where(x => x.CampaignId == null && x.Index != null && indexes.Contains(x.Index))
                    .WhereListed(db)
                    .ToListAsync(cancellationToken);

    public Task<EquipmentCategory?> GetEquipmentCategoryAsync(string index, CancellationToken cancellationToken = default) =>
        db.Set<EquipmentCategory>().AsNoTracking().FirstOrDefaultAsync(x => x.Index == index, cancellationToken);

    public async Task<IReadOnlyList<EquipmentCategory>> ListEquipmentCategoriesByIndexAsync(IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default) =>
        indexes.Count == 0 ? [] : await db.Set<EquipmentCategory>().AsNoTracking().Where(x => indexes.Contains(x.Index)).ToListAsync(cancellationToken);

    public async Task<IReadOnlyList<TrinketEntry>> ListTrinketsAsync(CancellationToken cancellationToken = default)
    {
        var entries = await db.Set<TrinketEntry>().AsNoTracking().ToListAsync(cancellationToken);
        if (entries.Count == 0)
        {
            return [];
        }

        var importedAt = await PackImportTimesAsync(cancellationToken);

        return entries
            .Where(e => importedAt.ContainsKey(e.Source) && InScope(e.Source))
            .GroupBy(e => e.Roll)
            .Select(g => g.OrderByDescending(e => importedAt[e.Source]).ThenBy(e => e.Source, StringComparer.Ordinal).First())
            .OrderBy(e => e.Roll)
            .ToList();
    }

    public async Task<IReadOnlyList<RollTable>> ListRollTablesAsync(CancellationToken cancellationToken = default)
    {
        var tables = await db.Set<RollTable>().AsNoTracking().ToListAsync(cancellationToken);
        if (tables.Count == 0)
        {
            return [];
        }

        var importedAt = await PackImportTimesAsync(cancellationToken);

        return tables
            .Where(t => importedAt.ContainsKey(t.Source) && InScope(t.Source))
            .GroupBy(t => t.Key, StringComparer.Ordinal)
            .Select(g => g.OrderByDescending(t => importedAt[t.Source]).ThenBy(t => t.Source, StringComparer.Ordinal).First())
            .OrderBy(t => t.Name, StringComparer.CurrentCultureIgnoreCase)
            .ThenBy(t => t.Key, StringComparer.Ordinal)
            .ToList();
    }

    public async Task<IReadOnlyList<RuleDefinition>> ListRulesAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<RuleDefinition>().AsNoTracking()).OrderBy(x => x.Title).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    public Task<RuleDefinition?> GetRuleAsync(string index, CancellationToken cancellationToken = default) =>
        db.Set<RuleDefinition>().AsNoTracking().FirstOrDefaultAsync(x => x.Index == index, cancellationToken);

    public async Task<IReadOnlyList<ReferenceEntry>> ListReferenceEntriesAsync(string kind, CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<ReferenceEntry>().AsNoTracking()).Where(x => x.Kind == kind).OrderBy(x => x.Name).ThenBy(x => x.Index).ToListAsync(cancellationToken);

    private async Task<Dictionary<string, DateTimeOffset>> PackImportTimesAsync(CancellationToken cancellationToken)
    {
        var imports = await db.ContentPacks.AsNoTracking()
            .Where(x => !x.IsBase)
            .Select(x => new { x.Id, x.ImportedAt })
            .ToListAsync(cancellationToken);
        return imports.ToDictionary(x => x.Id, x => x.ImportedAt, StringComparer.Ordinal);
    }
}
