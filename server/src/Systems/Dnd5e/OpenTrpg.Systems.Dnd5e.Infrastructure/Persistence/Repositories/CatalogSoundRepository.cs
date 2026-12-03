using OpenTrpg.Core.Application.ContentPacks;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Repositories;

internal sealed class CatalogSoundRepository(AppDbContext db, CatalogScopeContext scope) : ICatalogSoundRepository
{
    public async Task<IReadOnlyList<SoundDefinition>> ListSoundsAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<SoundDefinition>().AsNoTracking())
            .OrderBy(x => x.Name)
            .ThenBy(x => x.Index)
            .Select(x => new SoundDefinition
            {
                Index = x.Index,
                Name = x.Name,
                LocalizedJson = x.LocalizedJson,
                Format = x.Format,
                DurationMs = x.DurationMs,
                Sha256 = x.Sha256,
                Attribution = x.Attribution,
                ProvenanceJson = x.ProvenanceJson,
                Source = x.Source,
            })
            .ToListAsync(cancellationToken);

    public async Task<SoundDefinition?> GetSoundAsync(string index, CancellationToken cancellationToken = default) =>
        await db.Set<SoundDefinition>().AsNoTracking().FirstOrDefaultAsync(x => x.Index == index, cancellationToken);

    public async Task<IReadOnlyList<EventSoundDefinition>> ListEventSoundsAsync(CancellationToken cancellationToken = default) =>
        await Scoped(db.Set<EventSoundDefinition>().AsNoTracking()).OrderBy(x => x.Source).ThenBy(x => x.Event).ToListAsync(cancellationToken);

    private IQueryable<T> Scoped<T>(IQueryable<T> query)
        where T : class
    {
        if (scope.Current is not { } current)
        {
            return query;
        }

        var sources = current.Sources.ToList();
        return query.Where(x => sources.Contains(EF.Property<string>(x, "Source")));
    }
}
