using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal static class CatalogItems
{
    public static async Task<int> UpsertAsync(
        AppDbContext db,
        string source,
        IReadOnlyList<(string Index, ItemTemplateData Data)> items,
        DateTimeOffset now,
        CancellationToken cancellationToken)
    {
        var existing = await db.ItemTemplates
            .Where(x => x.CampaignId == null && x.Index != null && x.Source == source)
            .ToDictionaryAsync(x => x.Index!, StringComparer.Ordinal, cancellationToken);

        var added = new List<ItemTemplate>();
        foreach (var (index, data) in items)
        {
            if (existing.TryGetValue(index, out var item))
            {
                item.UpdateCatalog(data);
            }
            else
            {
                added.Add(ItemTemplate.CreateCatalog(source, index, data, now));
            }
        }

        db.ItemTemplates.AddRange(added);
        if (existing.Count > 0)
        {
            db.ChangeTracker.DetectChanges();
        }

        await db.SaveChangesAsync(cancellationToken);
        db.ChangeTracker.Clear();
        return items.Count;
    }

    public static async Task<int> DeleteUnusedAsync(AppDbContext db, string source, IReadOnlyCollection<string> keep, CancellationToken cancellationToken)
    {
        var candidates = db.ItemTemplates.Where(x => x.CampaignId == null && x.Source == source && !keep.Contains(x.Index!));
        var unused = candidates.Where(x =>
            !db.CharacterItems.Any(i => i.TemplateId == x.Id)
            && !db.ShopItems.Any(i => i.TemplateId == x.Id)
            && !db.PartyStashItems.Any(i => i.TemplateId == x.Id));

        await unused.ExecuteDeleteAsync(cancellationToken);
        return await candidates.CountAsync(cancellationToken);
    }
}
