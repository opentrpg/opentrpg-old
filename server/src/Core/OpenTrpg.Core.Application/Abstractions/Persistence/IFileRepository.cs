using OpenTrpg.Core.Domain.Files;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public interface IFileRepository
{
    Task<StoredFile?> GetAsync(Guid id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<StoredFile>> ListByIdsAsync(IReadOnlyCollection<Guid> ids, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<string>> ListStoragePathsByCampaignAsync(Guid campaignId, CancellationToken cancellationToken = default);

    Task<bool> IsReferencedAsync(Guid fileId, CancellationToken cancellationToken = default);

    void Add(StoredFile file);

    void Remove(StoredFile file);
}
