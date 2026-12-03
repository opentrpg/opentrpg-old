using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;

namespace OpenTrpg.Core.Infrastructure.Catalog;

internal sealed class CatalogSearchIndex(AppDbContext db, IEnumerable<ICatalogTranslationEntities> entities) : ICatalogSearchIndex
{
    public const string Column = nameof(ItemTemplate.SearchText);

    public void Prepare(object entity)
    {
        if (Searchable(entity.GetType()) is { } target)
        {
            entity.GetType().GetProperty(Column)!.SetValue(entity, Compose(entity, target, []));
        }
    }

    public async Task RebuildAsync(IReadOnlyCollection<string> sources, CancellationToken cancellationToken = default)
    {
        var wanted = sources.Distinct(StringComparer.Ordinal).ToList();
        if (wanted.Count == 0)
        {
            return;
        }

        var translations = await db.CatalogTranslations.AsNoTracking().Where(x => wanted.Contains(x.TargetSource)).ToListAsync(cancellationToken);
        foreach (var type in db.Model.GetEntityTypes().Select(e => e.ClrType).Where(t => t.GetProperty(Column) is not null).Distinct())
        {
            if (Searchable(type) is not { } target)
            {
                continue;
            }

            var patches = translations
                .Where(t => target.Types.Contains(t.ElementType, StringComparer.Ordinal))
                .ToLookup(t => (t.TargetSource, t.ElementIndex), t => Parse(t.Json));
            var load = typeof(CatalogSearchIndex).GetMethod(nameof(LoadAsync), System.Reflection.BindingFlags.NonPublic | System.Reflection.BindingFlags.Instance)!
                .MakeGenericMethod(type);
            foreach (var row in await (Task<List<object>>)load.Invoke(this, [wanted, cancellationToken])!)
            {
                var key = (Value(row, nameof(CatalogTranslation.Source)) ?? string.Empty, Value(row, target.KeyProperty) ?? string.Empty);
                db.Entry(row).Property(Column).CurrentValue = Compose(row, target, patches[key]);
            }
        }

        await db.SaveChangesAsync(cancellationToken);
        db.ChangeTracker.Clear();
    }

    private async Task<List<object>> LoadAsync<T>(List<string> sources, CancellationToken cancellationToken)
        where T : class =>
        (await db.Set<T>().AsTracking().Where(x => sources.Contains(EF.Property<string>(x, nameof(CatalogTranslation.Source)))).ToListAsync(cancellationToken))
        .Cast<object>()
        .ToList();

    private CatalogTranslationEntity? Searchable(Type type) =>
        entities.Select(e => e.Find(type)).FirstOrDefault(t => t is { SearchFields.Count: > 0 });

    private static string Compose(object row, CatalogTranslationEntity target, IEnumerable<JsonElement> patches) =>
        CatalogSearchText.Compose(
            target.SearchFields,
            target.SearchFields.Select(f => row.GetType().GetProperty(f)?.GetValue(row)),
            row.GetType().GetProperty(nameof(ItemTemplate.LocalizedJson))?.GetValue(row) as string,
            patches);

    private static string? Value(object row, string property) => row.GetType().GetProperty(property)?.GetValue(row) as string;

    private static JsonElement Parse(string json)
    {
        try
        {
            using var document = JsonDocument.Parse(json);
            return document.RootElement.Clone();
        }
        catch (JsonException)
        {
            return default;
        }
    }
}
