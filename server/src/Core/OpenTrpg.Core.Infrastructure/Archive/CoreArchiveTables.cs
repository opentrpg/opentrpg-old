using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Library;
using OpenTrpg.Core.Domain.Lore;
using OpenTrpg.Core.Domain.Maps;
using OpenTrpg.Core.Domain.Messages;
using OpenTrpg.Core.Domain.Sessions;
using OpenTrpg.Core.Infrastructure.Resources;
using static OpenTrpg.Core.Infrastructure.Archive.ArchiveColumnKind;

namespace OpenTrpg.Core.Infrastructure.Archive;

public static partial class CoreArchiveTables
{
    public const string Files = "files";
    public const string LibraryDocuments = "libraryDocuments";
    public const string ItemTemplates = "itemTemplates";
    public const string Characters = "characters";
    public const string CharacterItems = "characterItems";
    public const string Shops = "shops";
    public const string Lore = "lore";
    public const string Maps = "maps";

    public static IReadOnlyList<ArchiveTable> All { get; } = [.. CharacterTables(), .. ContentTables()];

    private static ArchiveTable[] CharacterTables() =>
    [
        new ArchiveTable<ItemTemplate>
        {
            Name = ItemTemplates,
            Query = (db, id) => db.ItemTemplates.Where(t => t.CampaignId == id),
            Columns = [new(nameof(ItemTemplate.CampaignId), Campaign)],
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
            OnImport = (character, row, scope) =>
            {
                var exportId = ArchiveJsonValue(row, nameof(Character.OwnerUserId));
                var hint = scope.Context.MemberName(exportId) ?? (exportId is null ? character.PreviousOwnerName : Strings.ArchiveFormerPlayer);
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
    ];

    private static string? ArchiveJsonValue(System.Text.Json.Nodes.JsonObject row, string property) =>
        row[ArchiveRowCodec.JsonName(property)] is System.Text.Json.Nodes.JsonValue value && value.TryGetValue<string>(out var text) ? text : null;

    private static string? Truncate(string? text, int max) => text is null || text.Length <= max ? text : text[..max];
}
