using OpenTrpg.Core.Domain.Releases;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public interface IReleaseRepository
{
    Task<AppRelease?> GetAsync(Guid id, CancellationToken cancellationToken = default);

    Task<AppRelease?> GetLatestAsync(CancellationToken cancellationToken = default);

    Task<AppRelease?> GetByBuildNumberAsync(int buildNumber, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<AppRelease>> ListAsync(CancellationToken cancellationToken = default);

    Task<bool> VersionExistsAsync(string version, CancellationToken cancellationToken = default);

    Task<bool> BuildNumberExistsAsync(int buildNumber, CancellationToken cancellationToken = default);

    void Add(AppRelease release);

    void Remove(AppRelease release);
}
