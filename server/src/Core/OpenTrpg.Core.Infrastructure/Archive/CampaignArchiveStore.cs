using System.Text.Json.Nodes;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Archive;
using OpenTrpg.Core.Infrastructure.Persistence;

namespace OpenTrpg.Core.Infrastructure.Archive;

/// <summary>The core tables of the archive over the database model (<see cref="CoreArchiveTables"/>).</summary>
internal sealed class CampaignArchiveStore(AppDbContext db) : ICampaignArchiveStore
{
    public async Task<CampaignArchiveData> ExportAsync(CampaignArchiveExportContext context, CancellationToken cancellationToken = default)
    {
        var codec = new ArchiveRowCodec(db.Model);
        var tables = await ArchiveTableSet.ExportAsync(CoreArchiveTables.All, new ArchiveExportScope(db, codec, context), cancellationToken);
        var id = context.CampaignId;

        // The files the campaign uses: map images, portraits, lore covers and attachments.
        var fileIds = await db.Maps.Where(m => m.CampaignId == id).Select(m => (Guid?)m.FileId)
            .Concat(db.Characters.Where(c => c.CampaignId == id).Select(c => c.PortraitFileId))
            .Concat(db.LoreEntries.Where(l => l.CampaignId == id).Select(l => l.CoverFileId))
            .Concat(db.LoreAttachments.Where(a => db.LoreEntries.Any(l => l.Id == a.LoreEntryId && l.CampaignId == id)).Select(a => (Guid?)a.FileId))
            .Where(f => f != null)
            .Distinct()
            .ToListAsync(cancellationToken);
        var files = (await db.StoredFiles.AsNoTracking()
                .Where(f => fileIds.Contains(f.Id) && f.CampaignId == id)
                .ToListAsync(cancellationToken))
            .OrderBy(f => f.CreatedAt)
            .ThenBy(f => f.Id)
            .ToList();

        var fogs = await db.MapFogs.AsNoTracking()
            .Where(f => db.Maps.Any(m => m.Id == f.MapId && m.CampaignId == id))
            .ToListAsync(cancellationToken);

        var documents = await (
                from recommendation in db.CampaignDocuments
                where recommendation.CampaignId == id
                join document in db.LibraryDocuments on recommendation.DocumentId equals document.Id
                join file in db.StoredFiles on document.FileId equals file.Id
                select new ArchivedLibraryDocument(document, file))
            .AsNoTracking()
            .ToListAsync(cancellationToken);

        var counts = tables.ToDictionary(t => t.Key, t => (t.Value as JsonArray)?.Count ?? 0, StringComparer.Ordinal);
        counts["fogs"] = fogs.Count;
        return new CampaignArchiveData(tables, files, fogs, documents, counts);
    }

    public Task<IReadOnlyList<object>> BuildAsync(JsonObject tables, CampaignArchiveImportContext context, CancellationToken cancellationToken = default) =>
        ArchiveTableSet.BuildAsync(CoreArchiveTables.All, tables, db, context, cancellationToken);

    public async Task<IReadOnlyList<LibraryDocumentMatch>> ListLibraryDocumentsAsync(CancellationToken cancellationToken = default) =>
        await (
                from document in db.LibraryDocuments
                join file in db.StoredFiles on document.FileId equals file.Id
                select new LibraryDocumentMatch(document.Id, document.IsSystem, document.Title, file.Sha256))
            .AsNoTracking()
            .ToListAsync(cancellationToken);

    public void Stage(IEnumerable<object> entities)
    {
        foreach (var entity in entities)
        {
            db.Add(entity);
        }
    }
}
