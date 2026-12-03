using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Library;
using OpenTrpg.Core.Domain.Lore;
using OpenTrpg.Core.Domain.Maps;
using OpenTrpg.Core.Domain.Messages;
using OpenTrpg.Core.Domain.Sessions;
using static OpenTrpg.Core.Infrastructure.Archive.ArchiveColumnKind;

namespace OpenTrpg.Core.Infrastructure.Archive;

public static partial class CoreArchiveTables
{
    private static ArchiveTable[] ContentTables() =>
    [
        new ArchiveTable<LoreEntry>
        {
            Name = Lore,
            Query = (db, id) => db.LoreEntries.Where(l => l.CampaignId == id),
            Columns =
            [
                new(nameof(LoreEntry.CampaignId), Campaign),
                new(nameof(LoreEntry.CoverFileId), Reference, Files),
                new(nameof(LoreEntry.CreatedByUserId), UserRequired),
                new(nameof(LoreEntry.ParentId), Reference, Lore),
            ],
        },
        new ArchiveTable<LoreAttachment>
        {
            Name = "loreAttachments",
            Query = (db, id) => db.LoreAttachments.Where(a => db.LoreEntries.Any(l => l.Id == a.LoreEntryId && l.CampaignId == id)),
            Columns =
            [
                new(nameof(LoreAttachment.LoreEntryId), Reference, Lore, Required: true),
                new(nameof(LoreAttachment.FileId), Reference, Files, Required: true),
            ],
        },
        new ArchiveTable<Map>
        {
            Name = Maps,
            Query = (db, id) => db.Maps.Where(m => m.CampaignId == id),
            Columns =
            [
                new(nameof(Map.CampaignId), Campaign),
                new(nameof(Map.FileId), Reference, Files, Required: true),
            ],
        },
        new ArchiveTable<MapPin>
        {
            Name = "mapPins",
            Query = (db, id) => db.MapPins.Where(p => db.Maps.Any(m => m.Id == p.MapId && m.CampaignId == id)),
            Columns =
            [
                new(nameof(MapPin.MapId), Reference, Maps, Required: true),
                new(nameof(MapPin.LinkedMapId), Reference, Maps),
                new(nameof(MapPin.LoreEntryId), Reference, Lore),
            ],
        },
        new ArchiveTable<GameSession>
        {
            Name = "sessions",
            Query = (db, id) => db.GameSessions.Where(s => s.CampaignId == id),
            Columns =
            [
                new(nameof(GameSession.CampaignId), Campaign),
                new(nameof(GameSession.CreatedByUserId), UserRequired),
            ],
        },
        new ArchiveTable<DirectMessage>
        {
            Name = "messages",
            Query = (db, id) => db.DirectMessages.Where(m => m.CampaignId == id),
            Columns =
            [
                new(nameof(DirectMessage.CampaignId), Campaign),
                new(nameof(DirectMessage.SenderUserId), UserRequired),
                new(nameof(DirectMessage.RecipientUserId), UserRequired),
                new(nameof(DirectMessage.CharacterId), Reference, Characters, Required: true),
            ],
        },
        new ArchiveTable<CampaignDocument>
        {
            Name = "campaignDocuments",
            Query = (db, id) => db.CampaignDocuments.Where(d => d.CampaignId == id),
            Columns =
            [
                new(nameof(CampaignDocument.CampaignId), Campaign),
                new(nameof(CampaignDocument.DocumentId), Reference, LibraryDocuments, Required: true, DropRowIfMissing: true),
            ],
        },
        new ArchiveTable<ChangeRequest>
        {
            Name = "changeRequests",
            Query = (db, id) => db.ChangeRequests.Where(r => r.CampaignId == id && r.Status != ChangeRequestStatus.Pending),
            Columns =
            [
                new(nameof(ChangeRequest.CampaignId), Campaign),
                new(nameof(ChangeRequest.CharacterId), Reference, Characters, Required: true),
                new(nameof(ChangeRequest.RequestedByUserId), UserRequired),
                new(nameof(ChangeRequest.ResolvedByUserId), UserOptional),
            ],
            OnImport = (request, _, _) => request.Status != ChangeRequestStatus.Pending,
        },
        new ArchiveTable<RestRequest>
        {
            Name = "restRequests",
            Query = (db, id) => db.RestRequests.Where(r => r.CampaignId == id && r.Status != RestRequestStatus.Pending),
            Columns =
            [
                new(nameof(RestRequest.CampaignId), Campaign),
                new(nameof(RestRequest.CharacterId), Reference, Characters, Required: true),
                new(nameof(RestRequest.RequestedByUserId), UserRequired),
                new(nameof(RestRequest.ResolvedByUserId), UserOptional),
            ],
            OnImport = (request, _, _) => request.Status != RestRequestStatus.Pending,
        },
    ];
}
