using OpenTrpg.Core.Application.ContentPacks;

namespace OpenTrpg.Core.Application.Abstractions;

public interface IContentPackImporter
{
    Task<ContentPackImportResultDto> ImportAsync(Stream json, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ContentPackDto>> ListAsync(CancellationToken cancellationToken = default);

    Task<bool> DeleteAsync(string id, CancellationToken cancellationToken = default);
}
