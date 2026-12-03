using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Core.Domain.Library;
using OpenTrpg.Core.Domain.Maps;

namespace OpenTrpg.Core.Application.Archive;

public sealed record ArchivedLibraryDocument(LibraryDocument Document, StoredFile File);

public sealed record CampaignArchiveData(
    JsonObject Tables,
    IReadOnlyList<StoredFile> Files,
    IReadOnlyList<MapFog> Fogs,
    IReadOnlyList<ArchivedLibraryDocument> Documents,
    IReadOnlyDictionary<string, int> Counts);

public sealed record LibraryDocumentMatch(Guid DocumentId, bool IsSystem, string Title, string Sha256);

public interface ICampaignArchiveStore
{
    Task<CampaignArchiveData> ExportAsync(CampaignArchiveExportContext context, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<object>> BuildAsync(JsonObject tables, CampaignArchiveImportContext context, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<LibraryDocumentMatch>> ListLibraryDocumentsAsync(CancellationToken cancellationToken = default);

    void Stage(IEnumerable<object> entities);
}
