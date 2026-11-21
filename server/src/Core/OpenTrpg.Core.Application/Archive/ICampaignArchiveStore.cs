using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Core.Domain.Library;
using OpenTrpg.Core.Domain.Maps;

namespace OpenTrpg.Core.Application.Archive;

/// <summary>A library document recommended in the campaign, with its file.</summary>
public sealed record ArchivedLibraryDocument(LibraryDocument Document, StoredFile File);

/// <summary>
/// What the store reads of a campaign for its archive: the rows of the core tables (<c>tables</c> in
/// <c>campaign.json</c>, already with export ids instead of user ids) and the files, fog masks and library documents
/// they reference, whose bytes go to <c>files/</c>.
/// </summary>
public sealed record CampaignArchiveData(
    JsonObject Tables,
    IReadOnlyList<StoredFile> Files,
    IReadOnlyList<MapFog> Fogs,
    IReadOnlyList<ArchivedLibraryDocument> Documents,
    IReadOnlyDictionary<string, int> Counts);

/// <summary>A library document of this instance, with the hash of its file (to reuse it instead of a copy).</summary>
public sealed record LibraryDocumentMatch(Guid DocumentId, bool IsSystem, string Title, string Sha256);

/// <summary>
/// Persistence of the campaign archive: reads the core tables of a campaign and builds them back, with new ids, for
/// another campaign. Implemented over the database model, so every column of those tables travels; references are
/// rewritten with the id map of <see cref="CampaignArchiveImportContext"/>.
/// </summary>
public interface ICampaignArchiveStore
{
    Task<CampaignArchiveData> ExportAsync(CampaignArchiveExportContext context, CancellationToken cancellationToken = default);

    /// <summary>
    /// Builds the untracked core entities of <paramref name="tables"/> for the new campaign. The ids of the files and
    /// library documents must already be mapped in <paramref name="context"/> ("files", "libraryDocuments").
    /// Throws <see cref="CampaignArchiveErrors.Invalid"/> on data it cannot accept.
    /// </summary>
    Task<IReadOnlyList<object>> BuildAsync(JsonObject tables, CampaignArchiveImportContext context, CancellationToken cancellationToken = default);

    /// <summary>The documents of the library with the hash of their file.</summary>
    Task<IReadOnlyList<LibraryDocumentMatch>> ListLibraryDocumentsAsync(CancellationToken cancellationToken = default);

    /// <summary>Adds the built entities to the unit of work (saved by the caller, all at once).</summary>
    void Stage(IEnumerable<object> entities);
}
