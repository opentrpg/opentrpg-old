using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Library;
using OpenTrpg.Core.Domain.Lore;
using OpenTrpg.Core.Domain.Maps;
using OpenTrpg.Core.Domain.Messages;
using OpenTrpg.Core.Domain.Sessions;
using static OpenTrpg.Core.Infrastructure.Archive.ArchiveColumnKind;

namespace OpenTrpg.Core.Infrastructure.Archive;

/// <summary>
/// The core tables of the campaign archive, in the order they are built. Not archived: members (they travel as names),
/// invitations, ownership transfers, reminders (generated again), RSVPs (they belong to users), pending change and rest
/// requests, the content packs a campaign enables (named in the manifest) and the fog masks and files (their own sections).
/// </summary>
public static class CoreArchiveTables
{
    public const string Files = "files";
    public const string LibraryDocuments = "libraryDocuments";
    public const string ItemTemplates = "itemTemplates";
    public const string Characters = "characters";
    public const string CharacterItems = "characterItems";
    public const string Shops = "shops";
    public const string Lore = "lore";
    public const string Maps = "maps";

    public static IReadOnlyList<ArchiveTable> All { get; } =
    [
        new ArchiveTable<ItemTemplate>
        {
            Name = ItemTemplates,
            Query = (db, id) => db.ItemTemplates.Where(t => t.CampaignId == id),
            Columns = [new(nameof(ItemTemplate.CampaignId), Campaign)],
            // Only the campaign's homebrew travels, and it can only come back as homebrew: never as a catalog item.
            OnImport = (template, _, scope) =>
            {
                scope.Codec.Set(template, nameof(ItemTemplate.Source), CatalogSources.Homebrew);
                scope.Codec.Set(template, nameof(ItemTemplate.Index), null);
                return true;
            },
        },
        new ArchiveTable<Character>
        {
            Name = Characters,
            Query = (db, id) => db.Characters.Where(c => c.CampaignId == id),
            Columns =
            [
                new(nameof(Character.CampaignId), Campaign),
                new(nameof(Character.OwnerUserId), UserOptional),
                new(nameof(Character.PortraitFileId), Reference, Files),
            ],
            // Without player in the new server; the name of the old one stays as a hint for the owner.
            OnImport = (character, row, scope) =>
            {
                var exportId = ArchiveJsonValue(row, nameof(Character.OwnerUserId));
                var hint = scope.Context.MemberName(exportId) ?? (exportId is null ? character.PreviousOwnerName : "Antiguo jugador");
                scope.Codec.Set(character, nameof(Character.PreviousOwnerName), Truncate(hint, Character.PreviousOwnerNameMaxLength));
                return true;
            },
        },
        new ArchiveTable<CharacterItem>
        {
            Name = CharacterItems,
            Query = (db, id) => db.CharacterItems.Where(i => i.CampaignId == id),
            Columns =
            [
                new(nameof(CharacterItem.CampaignId), Campaign),
                new(nameof(CharacterItem.CharacterId), Reference, Characters, Required: true),
                new(nameof(CharacterItem.TemplateId), Item),
            ],
        },
        new ArchiveTable<Shop>
        {
            Name = Shops,
            Query = (db, id) => db.Shops.Where(s => s.CampaignId == id),
            Columns = [new(nameof(Shop.CampaignId), Campaign)],
        },
        new ArchiveTable<ShopItem>
        {
            Name = "shopItems",
            Query = (db, id) => db.ShopItems.Where(i => db.Shops.Any(s => s.Id == i.ShopId && s.CampaignId == id)),
            Columns =
            [
                new(nameof(ShopItem.ShopId), Reference, Shops, Required: true),
                new(nameof(ShopItem.TemplateId), Item),
            ],
        },
        new ArchiveTable<PartyStashItem>
        {
            Name = "stashItems",
            Query = (db, id) => db.PartyStashItems.Where(i => i.CampaignId == id),
            Columns =
            [
                new(nameof(PartyStashItem.CampaignId), Campaign),
                new(nameof(PartyStashItem.AddedByUserId), UserRequired),
                new(nameof(PartyStashItem.TemplateId), Item),
            ],
        },
        new ArchiveTable<Transaction>
        {
            Name = "transactions",
            Query = (db, id) => db.Transactions.Where(t => t.CampaignId == id),
            Columns =
            [
                new(nameof(Transaction.CampaignId), Campaign),
                new(nameof(Transaction.ActorUserId), UserOptional),
                new(nameof(Transaction.CharacterId), Reference, Characters),
                new(nameof(Transaction.ShopId), Reference, Shops),
            ],
        },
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
            // The sender stands for "the DM"; the recipient is whoever gets the character when it is assigned.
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
            // Only history travels: a pending request would be applied by a DM of the new server without context.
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

    private static string? ArchiveJsonValue(System.Text.Json.Nodes.JsonObject row, string property) =>
        row[ArchiveRowCodec.JsonName(property)] is System.Text.Json.Nodes.JsonValue value && value.TryGetValue<string>(out var text) ? text : null;

    private static string? Truncate(string? text, int max) => text is null || text.Length <= max ? text : text[..max];
}
