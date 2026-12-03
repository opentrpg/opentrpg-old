using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Infrastructure.Catalog;

internal sealed class CatalogTranslationInterceptor : IMaterializationInterceptor
{
    public static readonly CatalogTranslationInterceptor Instance = new();

    public object InitializedInstance(MaterializationInterceptionData materializationData, object entity)
    {
        if (materializationData.QueryTrackingBehavior != QueryTrackingBehavior.TrackAll
            && materializationData.Context is Persistence.AppDbContext { Translations: { } overlay })
        {
            overlay.Apply(entity);
        }

        return entity;
    }
}

public sealed class CatalogTranslationOverlay(
    CatalogTranslationCache cache,
    IServiceProvider services,
    IEnumerable<ICatalogTranslationEntities> entities)
{
    private IReadOnlyList<string>? _languages;

    public void Apply(object entity)
    {
        if (cache.IsEmpty)
        {
            return;
        }

        var type = entity.GetType();
        if (entities.Select(e => e.Find(type)).FirstOrDefault(t => t is not null) is not { } target
            || type.GetProperty(target.KeyProperty)?.GetValue(entity) is not string key)
        {
            return;
        }

        var languages = _languages ??= services.GetService<IContentLanguages>()?.Current ?? [];
        if (languages.Count == 0)
        {
            return;
        }

        var source = type.GetProperty(nameof(CatalogTranslation.Source))?.GetValue(entity) as string;
        var scope = services.GetService<CatalogScopeContext>()?.Current;
        var rows = target.Types
            .SelectMany(t => cache.For(t, key))
            .Where(r => r.TargetSource == source && languages.Contains(r.Language, StringComparer.Ordinal))
            .Where(r => scope is null || (scope.Allows(r.Source) && scope.Allows(r.TargetSource)))
            .OrderBy(r => r.Order)
            .ToList();
        if (rows.Count == 0)
        {
            return;
        }

        var translated = new TranslatedEntity(entity);
        foreach (var row in rows)
        {
            translated.Apply(row.Language, row.Patch);
        }
    }
}
