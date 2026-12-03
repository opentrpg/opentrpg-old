using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Application.Abstractions;

public interface ICatalogTranslationCache
{
    Task ReloadAsync(CancellationToken cancellationToken = default);
}

public interface ICatalogTranslationStore
{
    Task ReplaceAsync(string source, IReadOnlyList<CatalogTranslation> rows, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<CatalogTranslation>> ListTargetingAsync(string targetSource, CancellationToken cancellationToken = default);
}

public sealed record CatalogTranslationEntity(IReadOnlyList<string> Types, string KeyProperty);

public interface ICatalogTranslationEntities
{
    CatalogTranslationEntity? Find(Type entityType);
}
