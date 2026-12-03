using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public interface IContentPackRepository
{
    Task<IReadOnlyList<ContentPack>> ListBySystemAsync(string systemId, CancellationToken cancellationToken = default);

    Task<IReadOnlyDictionary<string, string>> ListLanguagesAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<string>> ListEnabledAsync(Guid campaignId, CancellationToken cancellationToken = default);

    Task ReplaceEnabledAsync(Guid campaignId, IReadOnlyCollection<string> packIds, Guid userId, DateTimeOffset now, CancellationToken cancellationToken = default);
}
