using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Catalog;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Infrastructure.Persistence.Repositories;

internal sealed class ItemTemplateRepository(AppDbContext db, IGameSystemRegistry systems) : IItemTemplateRepository
{
    public async Task<(IReadOnlyList<ItemTemplate> Items, int Total)> SearchAsync(
        Guid campaignId,
        ItemFilter filter,
        ItemSource source,
        int skip,
        int take,
        CancellationToken cancellationToken = default)
    {
        var query = source switch
        {
            ItemSource.Srd => db.ItemTemplates.AsNoTracking().Where(x => x.CampaignId == null),
            ItemSource.Homebrew => db.ItemTemplates.AsNoTracking().Where(x => x.CampaignId == campaignId),
            _ => db.ItemTemplates.AsNoTracking().Where(x => x.CampaignId == null || x.CampaignId == campaignId),
        };
        query = query.WhereInCampaign(db, campaignId, BaseSources());

        if (filter.Search is { } search)
        {
            // Also by the localized names of the packs and by the glossary matches the app sends (ADR 0013).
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

        if (filter.Indexes is { Count: > 0 } indexes)
        {
            query = query.Where(x => x.Index != null && indexes.Contains(x.Index));
        }

        if (filter.MagicOnly)
        {
            query = query.Where(x => x.Rarity != null);
        }

        var total = await query.CountAsync(cancellationToken);
        var ordered = filter.Sort switch
        {
            ItemSort.Price => query.OrderBy(x => x.Cost == null).ThenBy(x => x.Cost).ThenBy(x => x.Name),
            ItemSort.PriceDescending => query.OrderBy(x => x.Cost == null).ThenByDescending(x => x.Cost).ThenBy(x => x.Name),
            _ => query.OrderBy(x => x.Name),
        };
        var items = await ordered.ThenBy(x => x.Index).ThenBy(x => x.Id).Skip(skip).Take(take).ToListAsync(cancellationToken);
        return (items, total);
    }

    public Task<ItemTemplate?> GetVisibleAsync(Guid campaignId, Guid id, CancellationToken cancellationToken = default) =>
        db.ItemTemplates.AsNoTracking().FirstOrDefaultAsync(x => x.Id == id && (x.CampaignId == null || x.CampaignId == campaignId), cancellationToken);

    public Task<ItemTemplate?> GetSelectableAsync(Guid campaignId, Guid id, CancellationToken cancellationToken = default) =>
        db.ItemTemplates.AsNoTracking().Where(x => x.Id == id).WhereInCampaign(db, campaignId, BaseSources()).FirstOrDefaultAsync(cancellationToken);

    public Task<ItemTemplate?> GetHomebrewAsync(Guid campaignId, Guid id, CancellationToken cancellationToken = default) =>
        db.ItemTemplates.FirstOrDefaultAsync(x => x.Id == id && x.CampaignId == campaignId, cancellationToken);

    public async Task<IReadOnlyList<ItemTemplate>> ListByIdsAsync(IReadOnlyCollection<Guid> ids, CancellationToken cancellationToken = default) =>
        ids.Count == 0 ? [] : await db.ItemTemplates.AsNoTracking().Where(x => ids.Contains(x.Id)).ToListAsync(cancellationToken);

    public async Task<bool> IsInUseAsync(Guid id, CancellationToken cancellationToken = default) =>
        await db.CharacterItems.AnyAsync(x => x.TemplateId == id, cancellationToken)
        || await db.ShopItems.AnyAsync(x => x.TemplateId == id, cancellationToken);

    private List<string> BaseSources() => systems.All.SelectMany(s => s.Info.BaseCatalogSources).ToList();

    public void Add(ItemTemplate template) => db.ItemTemplates.Add(template);

    public void Remove(ItemTemplate template) => db.ItemTemplates.Remove(template);
}
