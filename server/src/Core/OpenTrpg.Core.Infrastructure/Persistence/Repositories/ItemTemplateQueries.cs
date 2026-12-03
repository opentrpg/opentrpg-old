using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Infrastructure.Persistence.Repositories;

public static class ItemTemplateQueries
{
    public static IQueryable<ItemTemplate> WhereTags(this IQueryable<ItemTemplate> query, ItemFilter filter)
    {
        ArgumentNullException.ThrowIfNull(filter);
        foreach (var required in filter.Tags ?? [])
        {
            query = query.Where(x => x.SystemTags.Contains(required));
        }

        if (filter.Tag is { } tag && filter.SubcategoryPrefix is { } either && filter.TagOrSubcategory)
        {
            return query.Where(x => x.SystemTags.Contains(tag) || x.Subcategory.ToLower().StartsWith(either));
        }

        if (filter.SubcategoryPrefix is { } prefix)
        {
            query = query.Where(x => x.Subcategory.ToLower().StartsWith(prefix));
        }

        if (filter.Tag is { } only)
        {
            query = query.Where(x => x.SystemTags.Contains(only));
        }

        return query;
    }
}
