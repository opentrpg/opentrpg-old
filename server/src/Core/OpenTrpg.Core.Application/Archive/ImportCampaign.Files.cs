using OpenTrpg.Core.Application.Resources;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Core.Domain.Library;
using OpenTrpg.Core.Domain.Maps;
using OpenTrpg.Core.Domain.Sessions;
using OpenTrpg.Core.Domain.Users;
using Microsoft.Extensions.Logging;

namespace OpenTrpg.Core.Application.Archive;

public sealed partial class ImportCampaignHandler
{
    private void PlanFiles(ImportPlan plan, CampaignArchiveReader reader, JsonObject data)
    {
        foreach (var row in ArchiveJson.Objects(data, "files"))
        {
            var oldId = ArchiveJson.Guid(row, "id");
            if (!EnumNames.TryParse<FileKind>(ArchiveJson.OptionalString(row, "kind", 32), out var kind) || !kind.BelongsToCampaign())
            {
                throw CampaignArchiveErrors.Invalid(Strings.ArchiveFileKindInvalid);
            }

            var sha = ArchiveJson.String(row, "sha256", StoredFile.Sha256Length);
            var checkedFile = CheckFile(reader, sha, kind);
            var fileName = CleanFileName(ArchiveJson.OptionalString(row, "fileName", 4096), FileContent.ExtensionFor(checkedFile.ContentType));
            plan.Files.Add(new PendingFile(plan.Context.MapNew("files", oldId), plan.Campaign.Id, kind, fileName, checkedFile));
        }

        plan.Context.Count("files", plan.Files.Count);
    }

    private async Task PlanDocumentsAsync(ImportPlan plan, CampaignArchiveReader reader, JsonObject data, bool isAdmin, CancellationToken cancellationToken)
    {
        var rows = ArchiveJson.Objects(data, "libraryDocuments").ToList();
        if (rows.Count == 0)
        {
            return;
        }

        var library = await store.ListLibraryDocumentsAsync(cancellationToken);
        var skipped = 0;
        foreach (var row in rows)
        {
            var oldId = ArchiveJson.Guid(row, "id");
            var title = ArchiveJson.OptionalString(row, "title", LibraryDocument.TitleMaxLength) ?? Strings.ArchiveDefaultDocumentTitle;
            var isSystem = ArchiveJson.OptionalBool(row, "isSystem") ?? false;
            var file = ArchiveJson.OptionalObject(row, "file");
            var sha = file is null ? null : ArchiveJson.OptionalString(file, "sha256", StoredFile.Sha256Length);

            var existing = library.FirstOrDefault(d => sha is not null && d.Sha256 == sha)
                ?? (isSystem ? library.FirstOrDefault(d => d.IsSystem && string.Equals(d.Title, title, StringComparison.Ordinal)) : null);
            if (existing is not null)
            {
                plan.Context.MapExisting("libraryDocuments", oldId, existing.DocumentId);
                continue;
            }

            if (isSystem || sha is null || !isAdmin || !reader.Has(CampaignArchiveFormat.FileEntry(sha)))
            {
                skipped++;
                continue;
            }

            var checkedFile = CheckFile(reader, sha, FileKind.LibraryDocument);
            var fileId = Guid.NewGuid();
            var fileName = CleanFileName(ArchiveJson.OptionalString(file!, "fileName", 4096), FileContent.ExtensionFor(checkedFile.ContentType));
            plan.Files.Add(new PendingFile(fileId, null, FileKind.LibraryDocument, fileName, checkedFile));
            var category = EnumNames.TryParse<LibraryCategory>(ArchiveJson.OptionalString(row, "category", 32), out var parsed) ? parsed : LibraryCategory.Other;
            var document = LibraryDocument.Create(
                title,
                ArchiveJson.OptionalString(row, "description", LibraryDocument.DescriptionMaxLength),
                category,
                fileId,
                isSystem: false,
                plan.Context.ImporterUserId,
                plan.Context.Now);
            plan.Documents.Add(document);
            plan.Context.MapExisting("libraryDocuments", oldId, document.Id);
        }

        if (skipped > 0)
        {
            plan.Context.Warn(
                string.Format(Strings.ArchiveDocumentsSkipped, skipped));
        }
    }

    private void PlanFogs(ImportPlan plan, CampaignArchiveReader reader, JsonObject data)
    {
        var maps = plan.Entities.OfType<Map>().ToDictionary(m => m.Id);
        var withFog = new HashSet<Guid>();
        foreach (var row in ArchiveJson.Objects(data, "fogs"))
        {
            var mapId = plan.Context.Require("maps", ArchiveJson.Guid(row, "mapId"));
            if (!withFog.Add(mapId))
            {
                throw CampaignArchiveErrors.Invalid(Strings.ArchiveFogTwice);
            }

            var sha = ArchiveJson.String(row, "sha256", StoredFile.Sha256Length);
            var path = reader.Extract(sha);
            if (new FileInfo(path).Length > MapFog.MaxBytes)
            {
                throw CampaignArchiveErrors.Invalid(Strings.ArchiveFogTooLarge);
            }

            var png = File.ReadAllBytes(path);
            using var stream = new MemoryStream(png, writable: false);
            var size = FileContent.Detect(stream) == DetectedFileType.Png ? ImageHeaderReader.Read(stream, DetectedFileType.Png) : null;
            if (size is null || size.Value.Width != ArchiveJson.OptionalInt(row, "widthPx") || size.Value.Height != ArchiveJson.OptionalInt(row, "heightPx"))
            {
                throw CampaignArchiveErrors.Invalid(Strings.ArchiveFogNotPng);
            }

            plan.Fogs.Add(MapFog.Create(mapId, png, size.Value.Width, size.Value.Height));
        }

        foreach (var (id, map) in maps)
        {
            if (map.HasFog && !withFog.Contains(id))
            {
                map.RemoveFog(plan.Context.Now);
            }
            else if (!map.HasFog && withFog.Contains(id))
            {
                map.MarkFogChanged(plan.Context.Now);
            }
        }

        plan.Context.Count("fogs", plan.Fogs.Count);
    }

    private CheckedFile CheckFile(CampaignArchiveReader reader, string sha256, FileKind kind)
    {
        var path = reader.Extract(sha256);
        using var stream = File.OpenRead(path);
        if (stream.Length == 0 || stream.Length > storage.MaxUploadBytes)
        {
            throw CampaignArchiveErrors.Invalid(Strings.ArchiveFileEmptyOrTooLarge);
        }

        var detected = FileContent.Detect(stream);
        var contentType = FileContent.ContentTypeFor(kind, detected)
            ?? throw CampaignArchiveErrors.Invalid(string.Format(Strings.ArchiveFileTypeMismatch, FileContent.NotAllowedMessage(kind)));
        ImageSize? size = null;
        if (contentType.StartsWith("image/", StringComparison.Ordinal))
        {
            size = ImageHeaderReader.Read(stream, detected!.Value)
                ?? throw CampaignArchiveErrors.Invalid(Strings.ArchiveImageInvalid);
        }

        return new CheckedFile(path, contentType, size);
    }
}
