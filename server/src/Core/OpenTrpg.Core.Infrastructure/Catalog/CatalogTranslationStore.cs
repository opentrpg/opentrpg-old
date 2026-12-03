using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;

namespace OpenTrpg.Core.Infrastructure.Catalog;

internal sealed class CatalogTranslationStore(AppDbContext db) : ICatalogTranslationStore
{
    public async Task ReplaceAsync(string source, IReadOnlyList<CatalogTranslation> rows, CancellationToken cancellationToken = default)
    {
        await db.CatalogTranslations.Where(x => x.Source == source).ExecuteDeleteAsync(cancellationToken);
        if (rows.Count > 0)
        {
            db.CatalogTranslations.AddRange(rows);
            await db.SaveChangesAsync(cancellationToken);
            db.ChangeTracker.Clear();
        }
    }

    public async Task<IReadOnlyList<CatalogTranslation>> ListTargetingAsync(string targetSource, CancellationToken cancellationToken = default) =>
        await db.CatalogTranslations.AsNoTracking().Where(x => x.TargetSource == targetSource).ToListAsync(cancellationToken);
}
