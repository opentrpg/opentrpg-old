using System.Text.Json.Nodes;

namespace OpenTrpg.Core.Application.Archive;

public interface ICampaignArchiveContributor
{
    string SystemId { get; }

    Task<JsonObject> ExportAsync(CampaignArchiveExportContext context, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<object>> ImportAsync(JsonObject data, CampaignArchiveImportContext context, CancellationToken cancellationToken = default);
}

public sealed record ArchiveMember(string ExportId, string DisplayName, string? Role);
