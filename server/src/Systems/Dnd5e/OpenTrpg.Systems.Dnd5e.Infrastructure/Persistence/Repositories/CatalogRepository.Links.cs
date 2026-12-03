using Microsoft.EntityFrameworkCore;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Repositories;

internal sealed partial class CatalogRepository
{
    private sealed record LinkName(string Index, string Name);

    public Task<OptionDefinition?> GetOptionAsync(string index, CancellationToken cancellationToken = default) =>
        db.Set<OptionDefinition>().AsNoTracking().FirstOrDefaultAsync(x => x.Index == index, cancellationToken);

    public async Task<IReadOnlyDictionary<string, string>> ListLinkNamesAsync(
        string type, IReadOnlyCollection<string> indexes, CancellationToken cancellationToken = default)
    {
        var wanted = indexes.Distinct(StringComparer.Ordinal).ToList();
        if (wanted.Count == 0)
        {
            return new Dictionary<string, string>(StringComparer.Ordinal);
        }

        var rows = type switch
        {
            CatalogLinks.Spell => await Names(db.Set<SpellDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new LinkName(x.Index, x.Name))),
            CatalogLinks.Item => await Names(db.ItemTemplates.AsNoTracking().Where(x => x.CampaignId == null && x.Index != null && wanted.Contains(x.Index)).Select(x => new LinkName(x.Index!, x.Name))),
            CatalogLinks.Feat => await Names(db.Set<OptionDefinition>().AsNoTracking().Where(x => x.SetId == OptionSets.Feats && wanted.Contains(x.Index)).Select(x => new LinkName(x.Index, x.Name))),
            CatalogLinks.Option => await Names(db.Set<OptionDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new LinkName(x.Index, x.Name))),
            CatalogLinks.Feature => await Names(db.Set<FeatureDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new LinkName(x.Index, x.Name))),
            CatalogLinks.Condition => await Names(db.Set<ConditionDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new LinkName(x.Index, x.Name))),
            CatalogLinks.Creature => await Names(db.Set<CreatureDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new LinkName(x.Index, x.Name))),
            CatalogLinks.Class => await Names(db.Set<ClassDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new LinkName(x.Index, x.Name))),
            CatalogLinks.Race => await Names(db.Set<RaceDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new LinkName(x.Index, x.Name))),
            CatalogLinks.Background => await Names(db.Set<BackgroundDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new LinkName(x.Index, x.Name))),
            CatalogLinks.Rule => await Names(db.Set<RuleDefinition>().AsNoTracking().Where(x => wanted.Contains(x.Index)).Select(x => new LinkName(x.Index, x.Title))),
            _ => new List<LinkName>(),
        };
        return rows
            .GroupBy(r => r.Index, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => g.First().Name, StringComparer.Ordinal);

        Task<List<LinkName>> Names(IQueryable<LinkName> query) => query.ToListAsync(cancellationToken);
    }
}
