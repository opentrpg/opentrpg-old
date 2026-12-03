using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Infrastructure.Persistence.Repositories;

public static class ItemQueries
{
    public static IQueryable<ItemTemplate> WhereListed(this IQueryable<ItemTemplate> query, AppDbContext db, IReadOnlyCollection<string> baseSources)
    {
        var bases = baseSources.ToList();
        return query.Where(x =>
            x.CampaignId != null
            || bases.Contains(x.Source)
            || db.ContentPacks.Any(p => p.Id == x.Source));
    }

    public static IQueryable<ItemTemplate> WhereInCampaign(this IQueryable<ItemTemplate> query, AppDbContext db, Guid campaignId, IReadOnlyCollection<string> baseSources)
    {
        var bases = baseSources.ToList();
        return query.Where(x =>
            x.CampaignId == campaignId
            || (x.CampaignId == null
                && (bases.Contains(x.Source)
                    || db.ContentPacks.Any(p => p.Id == x.Source && p.IsBase)
                    || db.CampaignContentPacks.Any(p => p.CampaignId == campaignId && p.PackId == x.Source))));
    }

    public static IQueryable<ItemTemplate> WhereInScope(this IQueryable<ItemTemplate> query, CatalogScope scope)
    {
        var sources = scope.Sources.ToList();
        var campaignId = scope.CampaignId;
        return query.Where(x => (x.CampaignId == null && sources.Contains(x.Source)) || (campaignId != null && x.CampaignId == campaignId));
    }
}
