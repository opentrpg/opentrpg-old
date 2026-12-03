using Microsoft.EntityFrameworkCore;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Repositories;

internal sealed partial class CatalogRepository
{
    public Task<OptionDefinition?> GetOptionAsync(string index, CancellationToken cancellationToken = default) =>
        db.Set<OptionDefinition>().AsNoTracking().FirstOrDefaultAsync(x => x.Index == index, cancellationToken);

    public async Task<IReadOnlyDictionary<string, CatalogLinkName>> ListLinkNamesAsync(
        string type, IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default)
    {
        var wanted = indexes.Distinct(StringComparer.Ordinal).ToList();
        if (wanted.Count == 0)
        {
            return new Dictionary<string, CatalogLinkName>(StringComparer.Ordinal);
        }

        var rows = type switch
        {
            CatalogLinks.Spell => await Names(db.Set<SpellDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new CatalogLinkName(x.Index, x.Name, x.Source, x.LocalizedJson))),
            CatalogLinks.Item => await Names(db.ItemTemplates.AsNoTracking().Where(x => x.CampaignId == null && x.Index != null && wanted.Contains(x.Index)).Select(x => new CatalogLinkName(x.Index!, x.Name, x.Source, x.LocalizedJson))),
            CatalogLinks.Feat => await Names(db.Set<OptionDefinition>().AsNoTracking().Where(x => x.SetId == OptionSets.Feats && wanted.Contains(x.Index)).Select(x => new CatalogLinkName(x.Index, x.Name, x.Source, x.LocalizedJson))),
            CatalogLinks.Option => await Names(db.Set<OptionDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new CatalogLinkName(x.Index, x.Name, x.Source, x.LocalizedJson))),
            CatalogLinks.Feature => await Names(db.Set<FeatureDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new CatalogLinkName(x.Index, x.Name, x.Source, x.LocalizedJson))),
            CatalogLinks.Condition => await Names(db.Set<ConditionDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new CatalogLinkName(x.Index, x.Name, x.Source, x.LocalizedJson))),
            CatalogLinks.Creature => await Names(db.Set<CreatureDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new CatalogLinkName(x.Index, x.Name, x.Source, x.LocalizedJson))),
            CatalogLinks.Class => await Names(db.Set<ClassDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new CatalogLinkName(x.Index, x.Name, x.Source, x.LocalizedJson))),
            CatalogLinks.Race => await Names(db.Set<RaceDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new CatalogLinkName(x.Index, x.Name, x.Source, x.LocalizedJson))),
            CatalogLinks.Background => await Names(db.Set<BackgroundDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new CatalogLinkName(x.Index, x.Name, x.Source, x.LocalizedJson))),
            CatalogLinks.Rule => await Names(db.Set<RuleDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new CatalogLinkName(x.Index, x.Title, x.Source, x.LocalizedJson))),
            _ => new List<CatalogLinkName>(),
        };
        return rows
            .GroupBy(r => r.Index, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => g.First(), StringComparer.Ordinal);

        Task<List<CatalogLinkName>> Names(IQueryable<CatalogLinkName> query) => query.ToListAsync(cancellationToken);
    }
}
