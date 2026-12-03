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

public partial class CampaignArchiveRoundTripTests(
    ArchiveSourceFactory source,
    ArchiveTargetFactory target,
    ArchiveTargetWithPackFactory targetWithPack,
    ArchiveTargetWithoutContributorFactory targetWithoutContributor)
    : IClassFixture<ArchiveSourceFactory>, IClassFixture<ArchiveTargetFactory>, IClassFixture<ArchiveTargetWithPackFactory>, IClassFixture<ArchiveTargetWithoutContributorFactory>
{
    private const string PackId = "sample-echoes";
    private const string Weaver = "sample-echoes-echo-weaver";
    private const string Feat = "sample-echoes-keen-ear";
    private const string PackItem = "Hand Thunder";

    private static readonly SemaphoreSlim SourceLock = new(1, 1);
    private static SourceCampaign? _source;

    private static IEnumerable<ArchiveTable> AllTables => CoreArchiveTables.All.Concat(Dnd5eCampaignArchiveContributor.Tables);

    [Fact]
    public async Task Every_guid_column_of_an_archived_table_is_a_key_or_a_rewritten_reference()
    {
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
        Assert.Equal("missing", preview.ContentPacks.Single(p => p.Id == PackId).Status);
        Assert.Equal(3, preview.Counts["characters"]);
        Assert.Equal(2, preview.UnassignedCharacters);
        Assert.NotEmpty(preview.Warnings);

        var campaignsBefore = await CountCampaignsAsync(target);
        var refused = await admin.ImportArchiveAsync(from.Archive);
        Assert.Equal(HttpStatusCode.BadRequest, refused.StatusCode);
        Assert.Contains("missing-packs", await refused.Content.ReadAsStringAsync(), StringComparison.Ordinal);
        Assert.Equal(campaignsBefore, await CountCampaignsAsync(target));

        var result = await admin.ImportArchiveOkAsync(from.Archive, allowMissingPacks: true);
        Assert.NotEqual(from.CampaignId, result.CampaignId);
        Assert.Equal(2, result.UnassignedCharacters);

        var sourceRows = await LoadAsync(source, from.CampaignId);
        var targetRows = await LoadAsync(target, result.CampaignId);
        foreach (var table in AllTables)
        {
            Assert.True(sourceRows[table.Name].Count == targetRows[table.Name].Count, $"{table.Name}: {sourceRows[table.Name].Count} → {targetRows[table.Name].Count}");
        }

        Assert.All(new[] { "characters", "characterItems", "shops", "shopItems", "stashItems", "transactions", "lore", "loreAttachments", "maps", "mapPins", "sessions", "messages", "campaignDocuments", "changeRequests", "restRequests", "itemTemplates" },
            name => Assert.NotEmpty(targetRows[name]));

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

            var characters = targetRows["characters"].Cast<Character>().ToList();
            Assert.All(characters, c => Assert.Null(c.OwnerUserId));
            Assert.Equal(["Player User", "Player User"], characters.Where(c => c.PreviousOwnerName is not null).Select(c => c.PreviousOwnerName!).ToArray());
            Assert.Null(characters.Single(c => c.Name == "Posadera").PreviousOwnerName);

            var session = await db.GameSessions.Include(s => s.Reminders).SingleAsync(s => s.CampaignId == result.CampaignId);
            Assert.NotEmpty(session.Reminders);
            Assert.Empty(await db.SessionRsvps.Where(r => r.SessionId == session.Id).ToListAsync());
            Assert.Empty(await db.CampaignInvitations.Where(i => i.CampaignId == result.CampaignId).ToListAsync());
            Assert.Equal([importer], await db.CampaignMembers.Where(m => m.CampaignId == result.CampaignId).Select(m => m.UserId).ToListAsync());

            Assert.DoesNotContain(targetRows["changeRequests"].Cast<ChangeRequest>(), r => r.Status == ChangeRequestStatus.Pending);
            Assert.DoesNotContain(targetRows["restRequests"].Cast<RestRequest>(), r => r.Status == RestRequestStatus.Pending);

            var items = targetRows["characterItems"].Cast<OpenTrpg.Core.Domain.Items.CharacterItem>().ToList();
            Assert.Contains(items, i => i.TemplateId is null && i.Overrides.Name == PackItem);
            var homebrew = (OpenTrpg.Core.Domain.Catalog.ItemTemplate)targetRows["itemTemplates"].Single();
            Assert.Contains(items, i => i.TemplateId == homebrew.Id);
            Assert.Equal(("homebrew", (string?)null), (homebrew.Source, homebrew.Index));

            Assert.True(targetRows["rules"].Cast<OpenTrpg.Systems.Dnd5e.Domain.Rules.Dnd5eCampaignRules>().Single().OptionalRules.Single().Index == "sample-echoes-inspiration");
        });

        var fighter = await GetAsync<CharacterDetailDto>(admin, ItemTestHelpers.CharacterUrl(await CharacterIdAsync(target, result.CampaignId, "Guerrera")));
        Assert.Equal(from.Portrait, await (await admin.GetAsync(fighter.PortraitUrl)).Content.ReadAsByteArrayAsync());
        var maps = await GetAsync<JsonArray>(admin, $"/api/v1/campaigns/{result.CampaignId}/maps");
        var foggy = maps.Single(m => m!["name"]!.GetValue<string>() == "Mapa con niebla")!;
        var fog = await admin.GetAsync($"/api/v1/maps/{foggy["id"]!.GetValue<string>()}/fog");
        Assert.Equal(HttpStatusCode.OK, fog.StatusCode);
        Assert.Equal(from.Fog, await fog.Content.ReadAsByteArrayAsync());

        Assert.Equal(("fighter", 4), (fighter.Classes.Single().ClassIndex, fighter.Classes.Single().Level));
        Assert.Equal(from.FighterHitPoints, fighter.HitPointsCurrent);
        var invalid = Assert.Single(fighter.InvalidChoices);
        Assert.Equal((Feat, "pack-disabled"), (invalid.Item.Index, invalid.Code));
        var weaver = await GetAsync<CharacterDetailDto>(admin, ItemTestHelpers.CharacterUrl(await CharacterIdAsync(target, result.CampaignId, "Tejedora")));
        Assert.Equal(Weaver, weaver.Classes.Single().ClassIndex);

        await target.WithDbAsync(async db => Assert.True(await db.CampaignDocuments.AnyAsync(d => d.CampaignId == result.CampaignId)));
    }
}
