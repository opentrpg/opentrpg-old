using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json.Nodes;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Content;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Archive;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Infrastructure.Archive;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Archive;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Archive;

/// <summary>The server a campaign is exported from (SRD and the fictitious example pack).</summary>
public sealed class ArchiveSourceFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

/// <summary>A server without the example pack.</summary>
public sealed class ArchiveTargetFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

/// <summary>A server that has the example pack too.</summary>
public sealed class ArchiveTargetWithPackFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

/// <summary>A server whose D&amp;D 5e module adds nothing to the archive (no <see cref="ICampaignArchiveContributor"/>).</summary>
public sealed class ArchiveTargetWithoutContributorFactory : ApiFactory
{
    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        base.ConfigureWebHost(builder);
        builder.ConfigureTestServices(services => services.RemoveAll<ICampaignArchiveContributor>());
    }
}

/// <summary>
/// Phase 39B end to end: a campaign with every kind of data travels from one test server to another (two in-memory
/// SQLite databases) and comes back with new ids, the same rows and references, its files, without users, and with its
/// characters waiting to be assigned.
/// </summary>
public class CampaignArchiveRoundTripTests(
    ArchiveSourceFactory source,
    ArchiveTargetFactory target,
    ArchiveTargetWithPackFactory targetWithPack,
    ArchiveTargetWithoutContributorFactory targetWithoutContributor)
    : IClassFixture<ArchiveSourceFactory>, IClassFixture<ArchiveTargetFactory>, IClassFixture<ArchiveTargetWithPackFactory>, IClassFixture<ArchiveTargetWithoutContributorFactory>
{
    private const string PackId = "ecos-ejemplo";
    private const string Weaver = "ecos-ejemplo-tejedor";
    private const string Feat = "ecos-ejemplo-oido-fino";
    private const string PackItem = "Trueno de mano";

    private static readonly SemaphoreSlim SourceLock = new(1, 1);
    private static SourceCampaign? _source;

    private static IEnumerable<ArchiveTable> AllTables => CoreArchiveTables.All.Concat(Dnd5eCampaignArchiveContributor.Tables);

    [Fact]
    public async Task Every_guid_column_of_an_archived_table_is_a_key_or_a_rewritten_reference()
    {
        // The table names key the id map of the whole import: the core and the module never share one.
        Assert.Equal(AllTables.Count(), AllTables.Select(t => t.Name).Append(CoreArchiveTables.Files).Append(CoreArchiveTables.LibraryDocuments).Distinct().Count() - 2);

        await source.WithDbAsync(db =>
        {
            var codec = new ArchiveRowCodec(db.Model);
            foreach (var table in AllTables)
            {
                var handled = table.Columns.Select(c => c.Property).Concat(table.PlainGuids).Append(table.Key).OfType<string>().ToHashSet();
                var loose = codec.MappedProperties(table.EntityType)
                    .Where(p => (Nullable.GetUnderlyingType(p.ClrType) ?? p.ClrType) == typeof(Guid) && !handled.Contains(p.Name))
                    .Select(p => $"{table.Name}.{p.Name}")
                    .ToList();
                Assert.True(loose.Count == 0, $"Unclassified Guid columns: {string.Join(", ", loose)}");
            }

            return Task.CompletedTask;
        });
    }

    [Fact]
    public async Task A_whole_campaign_travels_with_new_ids_the_same_rows_and_references_and_its_files()
    {
        var from = await SourceAsync();
        var admin = await target.CreateAdminClientAsync();
        Guid importer = Guid.Empty;
        await target.WithDbAsync(async db => importer = (await db.Users.SingleAsync(u => u.Email == ApiFactory.AdminEmail)).Id);

        var preview = await admin.PreviewArchiveAsync(from.Archive);
        Assert.Equal((from.Name, "dnd5e", true), (preview.Name, preview.SystemId, preview.MissingPacks));
        Assert.Equal(("missing", PackId), (preview.ContentPacks.Single().Status, preview.ContentPacks.Single().Id));
        Assert.Equal(3, preview.Counts["characters"]);
        Assert.Equal(2, preview.UnassignedCharacters);
        Assert.NotEmpty(preview.Warnings);

        // Without the explicit option a missing pack stops the import, and nothing is created.
        var campaignsBefore = await CountCampaignsAsync(target);
        var refused = await admin.ImportArchiveAsync(from.Archive);
        Assert.Equal(HttpStatusCode.BadRequest, refused.StatusCode);
        Assert.Contains("missing-packs", await refused.Content.ReadAsStringAsync(), StringComparison.Ordinal);
        Assert.Equal(campaignsBefore, await CountCampaignsAsync(target));

        var result = await admin.ImportArchiveOkAsync(from.Archive, allowMissingPacks: true);
        Assert.NotEqual(from.CampaignId, result.CampaignId);
        Assert.Equal(2, result.UnassignedCharacters);

        // Same rows in every table (pending requests, invitations, reminders and RSVPs excluded on both sides)…
        var sourceRows = await LoadAsync(source, from.CampaignId);
        var targetRows = await LoadAsync(target, result.CampaignId);
        foreach (var table in AllTables)
        {
            Assert.True(sourceRows[table.Name].Count == targetRows[table.Name].Count, $"{table.Name}: {sourceRows[table.Name].Count} → {targetRows[table.Name].Count}");
        }

        Assert.All(new[] { "characters", "characterItems", "shops", "shopItems", "stashItems", "transactions", "lore", "loreAttachments", "maps", "mapPins", "sessions", "messages", "campaignDocuments", "changeRequests", "restRequests", "itemTemplates" },
            name => Assert.NotEmpty(targetRows[name]));

        // …with new ids, references inside the new campaign and every user replaced by the importer (or by nobody).
        await target.WithDbAsync(async db =>
        {
            var codec = new ArchiveRowCodec(db.Model);
            var newIds = AllTables.Where(t => t.Key is not null)
                .ToDictionary(t => t.Name, t => targetRows[t.Name].Select(e => (Guid)codec.Get(e, t.Key!)!).ToHashSet());
            newIds[CoreArchiveTables.Files] = (await db.StoredFiles.Where(f => f.CampaignId == result.CampaignId).Select(f => f.Id).ToListAsync()).ToHashSet();
            newIds[CoreArchiveTables.LibraryDocuments] = (await db.LibraryDocuments.Select(d => d.Id).ToListAsync()).ToHashSet();
            foreach (var table in AllTables)
            {
                if (table.Key is not null && table.KeyFrom is null)
                {
                    var oldIds = sourceRows[table.Name].Select(e => (Guid)codec.Get(e, table.Key)!).ToHashSet();
                    Assert.False(oldIds.Overlaps(newIds[table.Name]), $"{table.Name} kept an id of the source");
                }

                foreach (var row in targetRows[table.Name])
                {
                    foreach (var column in table.Columns)
                    {
                        var value = codec.Get(row, column.Property) as Guid?;
                        switch (column.Kind)
                        {
                            case ArchiveColumnKind.Campaign:
                                Assert.Equal(result.CampaignId, value);
                                break;
                            case ArchiveColumnKind.UserRequired:
                                Assert.Equal(importer, value);
                                break;
                            case ArchiveColumnKind.UserOptional:
                                Assert.Null(value);
                                break;
                            case ArchiveColumnKind.Reference when value is { } id:
                                Assert.True(newIds[column.Table!].Contains(id), $"{table.Name}.{column.Property} points outside the new campaign");
                                break;
                        }
                    }
                }
            }

            // The characters have no player: the old one is only a hint, and NPCs stay NPCs.
            var characters = targetRows["characters"].Cast<Character>().ToList();
            Assert.All(characters, c => Assert.Null(c.OwnerUserId));
            Assert.Equal(["Player User", "Player User"], characters.Where(c => c.PreviousOwnerName is not null).Select(c => c.PreviousOwnerName!).ToArray());
            Assert.Null(characters.Single(c => c.Name == "Posadera").PreviousOwnerName);

            // Reminders generated again for the future session; no RSVP, invitation or transfer travels.
            var session = await db.GameSessions.Include(s => s.Reminders).SingleAsync(s => s.CampaignId == result.CampaignId);
            Assert.NotEmpty(session.Reminders);
            Assert.Empty(await db.SessionRsvps.Where(r => r.SessionId == session.Id).ToListAsync());
            Assert.Empty(await db.CampaignInvitations.Where(i => i.CampaignId == result.CampaignId).ToListAsync());
            Assert.Equal([importer], await db.CampaignMembers.Where(m => m.CampaignId == result.CampaignId).Select(m => m.UserId).ToListAsync());

            // The pending requests stay behind; the resolved ones come as history.
            Assert.DoesNotContain(targetRows["changeRequests"].Cast<ChangeRequest>(), r => r.Status == ChangeRequestStatus.Pending);
            Assert.DoesNotContain(targetRows["restRequests"].Cast<RestRequest>(), r => r.Status == RestRequestStatus.Pending);

            // The item of the missing pack becomes a hand-made item with its name; the SRD and homebrew ones resolve.
            var items = targetRows["characterItems"].Cast<OpenTrpg.Core.Domain.Items.CharacterItem>().ToList();
            Assert.Contains(items, i => i.TemplateId is null && i.Overrides.Name == PackItem);
            var homebrew = (OpenTrpg.Core.Domain.Catalog.ItemTemplate)targetRows["itemTemplates"].Single();
            Assert.Contains(items, i => i.TemplateId == homebrew.Id);
            Assert.Equal(("homebrew", (string?)null), (homebrew.Source, homebrew.Index));

            // The campaign rules of the module came along.
            Assert.True(targetRows["rules"].Cast<OpenTrpg.Systems.Dnd5e.Domain.Rules.Dnd5eCampaignRules>().Single().StarterFeatsEnabled);
        });

        // The files: the same bytes, stored again for the new campaign.
        var fighter = await GetAsync<CharacterDetailDto>(admin, ItemTestHelpers.CharacterUrl(await CharacterIdAsync(target, result.CampaignId, "Guerrera")));
        Assert.Equal(from.Portrait, await (await admin.GetAsync(fighter.PortraitUrl)).Content.ReadAsByteArrayAsync());
        var maps = await GetAsync<JsonArray>(admin, $"/api/v1/campaigns/{result.CampaignId}/maps");
        var foggy = maps.Single(m => m!["name"]!.GetValue<string>() == "Mapa con niebla")!;
        var fog = await admin.GetAsync($"/api/v1/maps/{foggy["id"]!.GetValue<string>()}/fog");
        Assert.Equal(HttpStatusCode.OK, fog.StatusCode);
        Assert.Equal(from.Fog, await fog.Content.ReadAsByteArrayAsync());

        // The 5e sheet: the class and level of the source, and the feat of the missing pack flagged to replace it.
        Assert.Equal(("fighter", 4), (fighter.Classes.Single().ClassIndex, fighter.Classes.Single().Level));
        Assert.Equal(from.FighterHitPoints, fighter.HitPointsCurrent);
        var invalid = Assert.Single(fighter.InvalidChoices);
        Assert.Equal((Feat, "pack-disabled"), (invalid.Item.Index, invalid.Code));
        var weaver = await GetAsync<CharacterDetailDto>(admin, ItemTestHelpers.CharacterUrl(await CharacterIdAsync(target, result.CampaignId, "Tejedora")));
        Assert.Equal(Weaver, weaver.Classes.Single().ClassIndex);

        // The library document came in because the importer is an administrator.
        await target.WithDbAsync(async db => Assert.True(await db.CampaignDocuments.AnyAsync(d => d.CampaignId == result.CampaignId)));
    }

    [Fact]
    public async Task The_owner_assigns_the_characters_and_their_secret_messages_follow()
    {
        var from = await SourceAsync();
        var owner = await target.CreateSignedInUserAsync("Dueña nueva");
        var player = await target.CreateSignedInUserAsync("Jugadora nueva");
        var dm = await target.CreateSignedInUserAsync("DM nuevo");
        var result = await owner.Client.ImportArchiveOkAsync(from.Archive, allowMissingPacks: true);
        await owner.AddMemberAsync(result.CampaignId, player, CampaignScenario.PlayerRole);
        await owner.AddMemberAsync(result.CampaignId, dm, CampaignScenario.DmRole);
        var fighterId = await CharacterIdAsync(target, result.CampaignId, "Guerrera");

        // The roster shows who had each character; the player sees none of them yet.
        var roster = await GetAsync<List<CharacterSummaryDto>>(owner.Client, $"/api/v1/campaigns/{result.CampaignId}/characters");
        Assert.Equal("Player User", roster.Single(c => c.Id == fighterId).PreviousOwnerName);
        Assert.Null(roster.Single(c => c.Name == "Posadera").PreviousOwnerName);
        Assert.Empty(await GetAsync<JsonArray>(player.Client, $"/api/v1/campaigns/{result.CampaignId}/messages"));

        // Assigning is a direct action of the owner or a DM, never of a player, and only to a player.
        var url = $"{ItemTestHelpers.CharacterUrl(fighterId)}/owner";
        Assert.Equal(HttpStatusCode.Forbidden, (await player.Client.PutAsJsonAsync(url, new { ownerUserId = player.Id })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await owner.Client.PutAsJsonAsync(url, new { ownerUserId = dm.Id })).StatusCode);
        var assigned = await owner.Client.PutAsJsonAsync(url, new { ownerUserId = player.Id });
        Assert.True(assigned.StatusCode == HttpStatusCode.OK, await assigned.Content.ReadAsStringAsync());
        var detail = (await assigned.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal((player.Id, (string?)null), (detail.OwnerUserId, detail.PreviousOwnerName));
        await target.WithDbAsync(async db => Assert.False(await db.ChangeRequests.AnyAsync(r => r.CharacterId == fighterId && r.Status == ChangeRequestStatus.Pending)));

        // The secret message of that character now reaches its new player, still from "the DM".
        var messages = await GetAsync<JsonArray>(player.Client, $"/api/v1/campaigns/{result.CampaignId}/messages");
        var message = Assert.Single(messages)!;
        Assert.Equal("Sabes dónde está la llave.", message["body"]!.GetValue<string>());
        Assert.Equal(owner.Id, Guid.Parse(message["senderUserId"]!.GetValue<string>()));

        // The DM handles the other one; the count of unassigned characters drops to zero.
        var weaverId = await CharacterIdAsync(target, result.CampaignId, "Tejedora");
        Assert.Equal(HttpStatusCode.OK, (await dm.Client.PutAsJsonAsync($"{ItemTestHelpers.CharacterUrl(weaverId)}/owner", new { ownerUserId = player.Id })).StatusCode);
        roster = await GetAsync<List<CharacterSummaryDto>>(owner.Client, $"/api/v1/campaigns/{result.CampaignId}/characters");
        Assert.All(roster, c => Assert.Null(c.PreviousOwnerName));
    }

    [Fact]
    public async Task With_the_pack_installed_the_campaign_enables_it_and_nothing_is_flagged()
    {
        var from = await SourceAsync();
        var admin = await targetWithPack.CreateAdminClientAsync();
        await ImportPackAsync(admin);
        var user = await targetWithPack.CreateSignedInUserAsync();

        var preview = await user.Client.PreviewArchiveAsync(from.Archive);
        Assert.False(preview.MissingPacks);
        Assert.Equal("ok", preview.ContentPacks.Single().Status);

        var result = await user.Client.ImportArchiveOkAsync(from.Archive);
        var packs = await GetAsync<JsonArray>(user.Client, $"/api/v1/campaigns/{result.CampaignId}/content-packs");
        Assert.Contains(packs, p => p!["id"]!.GetValue<string>() == PackId && p["enabled"]!.GetValue<bool>());
        var fighter = await GetAsync<CharacterDetailDto>(user.Client, ItemTestHelpers.CharacterUrl(await CharacterIdAsync(targetWithPack, result.CampaignId, "Guerrera")));
        Assert.Empty(fighter.InvalidChoices);
        var inventory = await user.GetInventoryAsync(fighter.Id);
        Assert.Contains(inventory.Items, i => i.TemplateName == PackItem && i.TemplateId is not null);

        // A user who is not an administrator cannot add documents to the library of the instance: they are left out.
        Assert.Contains(result.Warnings, w => w.Contains("biblioteca", StringComparison.Ordinal));
        await targetWithPack.WithDbAsync(async db => Assert.False(await db.CampaignDocuments.AnyAsync(d => d.CampaignId == result.CampaignId)));
    }

    [Fact]
    public async Task A_system_without_contributor_imports_the_core_data_and_breaks_nothing()
    {
        var from = await SourceAsync();
        var user = await targetWithoutContributor.CreateSignedInUserAsync();

        var result = await user.Client.ImportArchiveOkAsync(from.Archive, allowMissingPacks: true);

        Assert.Contains(result.Warnings, w => w.Contains("sistema de juego", StringComparison.Ordinal));
        var rows = await LoadAsync(targetWithoutContributor, result.CampaignId);
        Assert.Equal(3, rows["characters"].Count);
        Assert.All(Dnd5eCampaignArchiveContributor.Tables, t => Assert.Empty(rows[t.Name]));

        // Exporting from it works too: the archive has no system part.
        var again = await user.Client.ExportArchiveAsync(result.CampaignId);
        Assert.DoesNotContain("system/dnd5e.json", ArchiveTestHelpers.ReadEntries(again).Keys);
    }

    [Fact]
    public async Task The_archive_of_the_source_carries_the_5e_part_and_names_the_packs_only()
    {
        var from = await SourceAsync();
        var entries = ArchiveTestHelpers.ReadEntries(from.Archive);

        Assert.Contains("system/dnd5e.json", entries.Keys);
        var system = ArchiveTestHelpers.ReadJsonEntry(from.Archive, "system/dnd5e.json")["tables"]!;
        Assert.Equal(3, system["sheets"]!.AsArray().Count);
        Assert.NotEmpty(system["classLevels"]!.AsArray());
        var manifest = ArchiveTestHelpers.ReadJsonEntry(from.Archive, "manifest.json");
        var pack = manifest["contentPacks"]!.AsArray().Single()!;
        Assert.Equal((PackId, "3.0.0"), (pack["id"]!.GetValue<string>(), pack["version"]!.GetValue<string>()));

        // The contents of the pack never travel: only its id, name and version, and the indexes the characters use.
        var json = string.Concat(entries.Where(e => e.Key.EndsWith(".json", StringComparison.Ordinal)).Select(e => Encoding.UTF8.GetString(e.Value)));
        Assert.DoesNotContain("Texto de ejemplo.", json, StringComparison.Ordinal);
        Assert.DoesNotContain("@example.com", json, StringComparison.Ordinal);
    }

    // ---- The source campaign -----------------------------------------------------------------------

    private sealed record SourceCampaign(Guid CampaignId, string Name, byte[] Archive, byte[] Portrait, byte[] Fog, int FighterHitPoints);

    /// <summary>Builds the source campaign once (shared by the tests of the class) and exports it as its owner.</summary>
    private async Task<SourceCampaign> SourceAsync()
    {
        await SourceLock.WaitAsync();
        try
        {
            return _source ??= await BuildSourceAsync();
        }
        finally
        {
            SourceLock.Release();
        }
    }

    private async Task<SourceCampaign> BuildSourceAsync()
    {
        var admin = await source.CreateAdminClientAsync();
        await ImportPackAsync(admin);
        var s = await source.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(PackId);
        var rules = await s.Dm.Client.PutAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/rules", new { starterFeatsEnabled = true });
        Assert.Equal(HttpStatusCode.OK, rules.StatusCode);
        await s.Owner.InviteAsync(s.CampaignId, s.Outsider, CampaignScenario.PlayerRole);

        // Characters: a fighter who takes the pack's feat at level 4, a weaver of the pack's class and an NPC.
        var fighter = await DraftAsync(s, "Guerrera", "fighter", 3, "champion");
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { fighter.Id } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
        var levelUp = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(fighter.Id)}/level-up", new
        {
            classIndex = "fighter",
            hitPointsRolled = 5,
            choices = new object[] { new { key = "asi", selected = new { feat = Feat } } },
        });
        Assert.True(levelUp.StatusCode == HttpStatusCode.OK, await levelUp.Content.ReadAsStringAsync());
        var weaver = await DraftAsync(s, "Tejedora", Weaver, 1, null);
        var npc = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/characters", new { name = "Posadera", ownerUserId = (Guid?)null });
        Assert.Equal(HttpStatusCode.Created, npc.StatusCode);

        // Inventory: SRD, homebrew and pack items.
        var longsword = await s.Dm.SrdItemIdAsync("Longsword");
        var packItem = await s.Dm.SrdItemIdAsync(PackItem);
        var homebrew = await s.Dm.Client.PostAsJsonAsync(ItemTestHelpers.ItemsUrl(s.CampaignId), new { name = "Amuleto casero", category = "MagicItem" });
        Assert.Equal(HttpStatusCode.Created, homebrew.StatusCode);
        var homebrewId = (await homebrew.Content.ReadFromJsonAsync<JsonObject>())!["id"]!.GetValue<Guid>();
        await s.Dm.AddItemAsync(fighter.Id, new { templateId = longsword });
        await s.Dm.AddItemAsync(fighter.Id, new { templateId = packItem });
        await s.Dm.AddItemAsync(fighter.Id, new { templateId = homebrewId });

        // A shop with a purchase (a transaction), and the party stash.
        var shop = (await (await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/shops", new { name = "Herrería" })).Content.ReadFromJsonAsync<JsonObject>())!;
        var shopId = shop["id"]!.GetValue<Guid>();
        var shopItem = (await (await s.Dm.Client.PostAsJsonAsync($"{ItemTestHelpers.ShopUrl(shopId)}/items", new { templateId = longsword, priceCp = 1500, stock = 3 })).Content.ReadFromJsonAsync<JsonObject>())!;
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PatchAsJsonAsync(ItemTestHelpers.ShopUrl(shopId), new { isOpen = true })).StatusCode);
        await s.Dm.GiveMoneyAsync(fighter.Id, 5000);
        var bought = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.ShopUrl(shopId)}/buy", new { characterId = fighter.Id, shopItemId = shopItem["id"]!.GetValue<Guid>() });
        Assert.True(bought.IsSuccessStatusCode, await bought.Content.ReadAsStringAsync());
        Assert.True((await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/stash/items", new { overrides = new { name = "Gema" }, quantity = 2 })).IsSuccessStatusCode);
        Assert.True((await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/stash/gold", new { deltaCp = 300 })).IsSuccessStatusCode);

        // Lore with a cover, a child entry and an attachment.
        var cover = await s.Dm.UploadOkAsync(ContentTestHelpers.Png(200, 100), "LoreAttachment", s.CampaignId);
        var lore = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/lore", new { title = "El valle", category = "Place", contentMarkdown = "Texto", visibility = "Players", coverFileId = cover.Id });
        Assert.Equal(HttpStatusCode.Created, lore.StatusCode);
        var loreId = (await lore.Content.ReadFromJsonAsync<JsonObject>())!["id"]!.GetValue<Guid>();
        await s.Dm.CreateLoreAsync(s.CampaignId, "La posada", parentId: loreId);
        var pdf = await s.Dm.UploadOkAsync(ContentTestHelpers.Pdf(), "LoreAttachment", s.CampaignId);
        Assert.True((await s.Dm.Client.PostAsJsonAsync($"/api/v1/lore/{loreId}/attachments", new { fileId = pdf.Id, caption = "Mapa antiguo" })).IsSuccessStatusCode);

        // Two maps: a pin linked to the other map and to the lore, and fog on the first one.
        var foggy = await s.Dm.CreateMapAsync(s.CampaignId, "Mapa con niebla");
        var other = await s.Dm.CreateMapAsync(s.CampaignId, "Mapa del sótano");
        var pin = await s.Dm.Client.PostAsJsonAsync($"/api/v1/maps/{foggy.Id}/pins", new { x = 0.5, y = 0.5, title = "Escalera", icon = "place", visibility = "Players", loreEntryId = loreId, linkedMapId = other.Id });
        Assert.Equal(HttpStatusCode.Created, pin.StatusCode);
        var fog = ContentTestHelpers.FogPng(64, 48);
        var fogBody = new ByteArrayContent(fog);
        fogBody.Headers.ContentType = new MediaTypeHeaderValue("image/png");
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PutAsync($"/api/v1/maps/{foggy.Id}/fog", fogBody)).StatusCode);

        // A future session with an RSVP, a secret message, a recommended library document and a portrait.
        var session = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/sessions", new { title = "Sesión 1", startsAt = DateTimeOffset.UtcNow.AddDays(7) });
        Assert.Equal(HttpStatusCode.Created, session.StatusCode);
        var sessionId = (await session.Content.ReadFromJsonAsync<JsonObject>())!["id"]!.GetValue<Guid>();
        Assert.True((await s.Player.Client.PutAsJsonAsync($"/api/v1/sessions/{sessionId}/rsvp", new { status = "Yes" })).IsSuccessStatusCode);
        Assert.True((await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/messages", new { characterIds = new[] { fighter.Id }, body = "Sabes dónde está la llave." })).IsSuccessStatusCode);
        var libraryFile = await admin.UploadOkAsync(ContentTestHelpers.Pdf(), "LibraryDocument", fileName: "bestiario.pdf");
        var document = (await (await admin.PostAsJsonAsync("/api/v1/library", new { title = "Bestiario de ejemplo", category = "Supplement", fileId = libraryFile.Id })).Content.ReadFromJsonAsync<JsonObject>())!;
        Assert.Equal(HttpStatusCode.NoContent, (await s.Dm.Client.PutAsJsonAsync($"{s.Url}/library/{document["id"]!.GetValue<Guid>()}", new { note = "Para el DM" })).StatusCode);
        var portrait = ContentTestHelpers.Png(64, 64);
        var portraitFile = await s.Player.UploadOkAsync(portrait, "Portrait", s.CampaignId, fighter.Id);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.CharacterUrl(fighter.Id)}/portrait", new { fileId = portraitFile.Id })).StatusCode);

        // Requests: an approved rest and a pending one; a resolved change request and a pending one.
        var rest = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(fighter.Id)}/rest-requests", new { kind = "long" });
        Assert.True(rest.IsSuccessStatusCode, await rest.Content.ReadAsStringAsync());
        var restId = (await rest.Content.ReadFromJsonAsync<JsonObject>())!["id"]!.GetValue<Guid>();
        Assert.True((await s.Dm.Client.PostAsync($"/api/v1/rest-requests/{restId}/approve", null)).IsSuccessStatusCode);
        Assert.True((await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(weaver.Id)}/rest-requests", new { kind = "long" })).IsSuccessStatusCode);
        await source.WithDbAsync(async db =>
        {
            var resolved = ChangeRequest.Create(s.CampaignId, fighter.Id, s.Player.Id, ChangeRequestTypes.AdjustMoney, "{\"deltaCp\":10}", DateTimeOffset.UtcNow);
            resolved.Approve(s.Dm.Id, "Vale", DateTimeOffset.UtcNow);
            db.ChangeRequests.Add(resolved);
            db.ChangeRequests.Add(ChangeRequest.Create(s.CampaignId, weaver.Id, s.Player.Id, ChangeRequestTypes.AdjustMoney, "{\"deltaCp\":20}", DateTimeOffset.UtcNow));
            await db.SaveChangesAsync();
        });

        var hitPoints = (await s.Player.GetCharacterAsync(fighter.Id)).HitPointsCurrent;
        var archive = await s.Owner.Client.ExportArchiveAsync(s.CampaignId);
        var name = (await GetAsync<JsonObject>(s.Owner.Client, s.Url))["name"]!.GetValue<string>();
        return new SourceCampaign(s.CampaignId, name, archive, portrait, fog, hitPoints);
    }

    private static async Task<CharacterDetailDto> DraftAsync(CampaignScenario s, string name, string classIndex, int level, string? subclass)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, name);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex, subclassIndex = subclass, level } },
            baseAbilities = new { str = 12, dex = 14, con = 13, @int = 15, wis = 10, cha = 8 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(character.Id)).StatusCode);
        return await s.Player.GetCharacterAsync(character.Id);
    }

    private static async Task ImportPackAsync(HttpClient admin)
    {
        var pack = await File.ReadAllTextAsync(Path.Combine(AppContext.BaseDirectory, "Fixtures", "content-pack-v3-example.json"));
        var response = await admin.PostAsync("/api/v1/admin/content-packs", new StringContent(pack, Encoding.UTF8, "application/json"));
        Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
    }

    private static async Task<Dictionary<string, IReadOnlyList<object>>> LoadAsync(ApiFactory factory, Guid campaignId)
    {
        var rows = new Dictionary<string, IReadOnlyList<object>>();
        await factory.WithDbAsync(async db =>
        {
            foreach (var table in AllTables)
            {
                rows[table.Name] = await table.LoadAsync(db, campaignId);
            }
        });
        return rows;
    }

    private static async Task<Guid> CharacterIdAsync(ApiFactory factory, Guid campaignId, string name)
    {
        var id = Guid.Empty;
        await factory.WithDbAsync(async db => id = await db.Characters.Where(c => c.CampaignId == campaignId && c.Name == name).Select(c => c.Id).SingleAsync());
        return id;
    }

    private static async Task<int> CountCampaignsAsync(ApiFactory factory)
    {
        var count = 0;
        await factory.WithDbAsync(async db => count = await db.Campaigns.CountAsync());
        return count;
    }

    private static async Task<T> GetAsync<T>(HttpClient client, string? url)
    {
        var response = await client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, $"{url}: {(int)response.StatusCode} {await response.Content.ReadAsStringAsync()}");
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }
}
