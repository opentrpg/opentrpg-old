using Microsoft.EntityFrameworkCore;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class Dnd5eCatalogSystem
{
    private async Task<TranslationTargets> LoadTranslationTargetsAsync(PackJson pack, CancellationToken cancellationToken)
    {
        var languages = await db.ContentPacks.AsNoTracking()
            .Where(x => x.SystemId == Dnd5eCatalogSources.SystemId && x.Kind == ContentPackKind.Content)
            .ToDictionaryAsync(x => x.Id, x => x.Language, StringComparer.Ordinal, cancellationToken);
        var sources = TranslationTargets.Sources(pack).Where(languages.ContainsKey).ToList();
        var elements = new Dictionary<(string Type, string Index), TranslationTarget>();
        foreach (var (type, indexes) in TranslationTargets.Requested(pack))
        {
            var load = typeof(Dnd5eCatalogSystem).GetMethod(nameof(LoadTargetsAsync), System.Reflection.BindingFlags.NonPublic | System.Reflection.BindingFlags.Instance)!
                .MakeGenericMethod(type.Entity);
            var found = await (Task<List<object>>)load.Invoke(this, [sources, indexes, type.Key, cancellationToken])!;
            foreach (var entity in found)
            {
                var index = (string)type.Entity.GetProperty(type.Key)!.GetValue(entity)!;
                var source = (string)type.Entity.GetProperty(nameof(CatalogTranslation.Source))!.GetValue(entity)!;
                elements.TryAdd((type.Name, index), new TranslationTarget(entity, source));
            }
        }

        return new TranslationTargets(languages, elements);
    }

    private async Task<List<object>> LoadTargetsAsync<T>(List<string> sources, IReadOnlyList<string> keys, string key, CancellationToken cancellationToken)
        where T : class =>
        (await db.Set<T>().AsNoTracking()
            .Where(x => sources.Contains(EF.Property<string>(x, nameof(CatalogTranslation.Source))) && keys.Contains(EF.Property<string>(x, key)))
            .ToListAsync(cancellationToken))
        .Cast<object>()
        .ToList();

    private async Task<PackImportResult> ImportTranslationAsync(ContentPackValidator validator, CancellationToken cancellationToken)
    {
        await DeletePackAsync(validator.Id, cancellationToken);
        await translationStore.ReplaceAsync(validator.Id, validator.Translations, cancellationToken);
        return new PackImportResult(validator.Id, validator.Name, validator.Version, validator.TranslatedCounts)
        {
            FormatVersion = ContentPackValidator.CurrentFormatVersion,
            Requires = validator.Requires,
            Language = validator.Language,
            Kind = ContentPackKind.Translation,
        };
    }

    private static PackChangePlan TranslationPlan(ContentPackValidator validator) =>
        new(validator.Id, validator.Version, null)
        {
            Kind = nameof(ContentPackKind.Translation),
            Language = validator.Language,
            Translates = validator.Requires,
            Translated = validator.TranslatedCounts,
        };

    private async Task<PackChangePlan> WithUntranslatedAsync(PackChangePlan plan, ContentPackValidator validator, CancellationToken cancellationToken)
    {
        var removed = plan.Removed.Select(r => (r.Type, r.Index)).ToHashSet();
        var missing = (await translationStore.ListTargetingAsync(validator.Id, cancellationToken))
            .Where(t => removed.Contains((t.ElementType, t.ElementIndex)))
            .Select(t => new PackElementRef(t.ElementType, t.ElementIndex, t.ElementIndex))
            .Distinct()
            .ToList();
        return plan with { Language = validator.Language, TranslationsWithoutTarget = missing };
    }
}
