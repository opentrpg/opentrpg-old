using OpenTrpg.Core.Application.ContentPacks;

namespace OpenTrpg.Core.Application.Abstractions;

public interface IContentPackImporter
{
    Task<ContentPackImportResultDto> ImportAsync(Stream json, bool confirm, CancellationToken cancellationToken = default);

    Task<ContentPackReportDto> PreviewAsync(Stream json, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ContentPackDto>> ListAsync(CancellationToken cancellationToken = default);

    Task<bool> DeleteAsync(string id, CancellationToken cancellationToken = default);
}
