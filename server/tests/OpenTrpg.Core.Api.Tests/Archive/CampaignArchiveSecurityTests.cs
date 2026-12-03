using System.IO.Compression;
using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests.Content;
using OpenTrpg.Core.Application.Archive;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests.Archive;

/// <summary>Host with small import limits, so the size and compression-bomb cases need only a few megabytes.</summary>
public sealed class SmallImportLimitsApiFactory : ApiFactory
{
    protected override void ConfigureWebHost(Microsoft.AspNetCore.Hosting.IWebHostBuilder builder)
    {
        base.ConfigureWebHost(builder);
        builder.UseSetting("Import:MaxCampaignArchiveMb", "3");
        builder.UseSetting("Import:MaxCampaignArchiveUncompressedMb", "4");
        builder.UseSetting("Import:MaxCampaignArchiveJsonMb", "1");
    }
}

/// <summary>
/// Phase 39B: the campaign archive is hostile input. Every malicious case answers 400 (or 413) and leaves nothing
/// behind: no campaign, no file row, no file on disk.
/// </summary>
public class CampaignArchiveSecurityTests(SmallImportLimitsApiFactory factory) : IClassFixture<SmallImportLimitsApiFactory>
{
    private static readonly byte[] MapImage = ContentTestHelpers.Png(640, 480);

    [Fact]
    public async Task A_minimal_archive_imports_as_a_new_campaign_of_the_importer()
    {
        var user = await factory.CreateSignedInUserAsync("Importadora");

        var result = await user.Client.ImportArchiveOkAsync(ArchiveTestHelpers.MinimalArchive(MapImage));

        var campaign = await user.Client.GetFromJsonAsync<JsonObject>($"/api/v1/campaigns/{result.CampaignId}");
        Assert.Equal(("Campaña de prueba", "Owner", "dnd5e"), (campaign!["name"]!.GetValue<string>(), campaign["myRole"]!.GetValue<string>(), campaign["systemId"]!.GetValue<string>()));
        var maps = await user.Client.GetFromJsonAsync<JsonArray>($"/api/v1/campaigns/{result.CampaignId}/maps");
        var map = Assert.Single(maps!)!;
        var image = await user.Client.GetAsync(map["url"]!.GetValue<string>());
        Assert.Equal(HttpStatusCode.OK, image.StatusCode);
        Assert.Equal(MapImage, await image.Content.ReadAsByteArrayAsync());
    }

    [Fact]
    public async Task A_dry_run_reports_the_archive_and_writes_nothing()
    {
        var user = await factory.CreateSignedInUserAsync();
        var before = await SnapshotAsync();

        var preview = await user.Client.PreviewArchiveAsync(ArchiveTestHelpers.MinimalArchive(MapImage));

        Assert.Equal(("Campaña de prueba", "dnd5e", 1, 1), (preview.Name, preview.SystemId, preview.Counts["maps"], preview.Counts["files"]));
        Assert.False(preview.MissingPacks);
        Assert.True(preview.SizeBytes > 0);
        Assert.Equal(before, await SnapshotAsync());
    }

    public static TheoryData<string> ForbiddenNames => new()
    {
        "../fuera.json",
        "files/../../fuera",
        "/etc/passwd",
        "files\\abc",
        "C:/Windows/win.ini",
        "otro/fichero.txt",
        "files/no-es-un-hash",
        "system/../campaign.json",
    };

    [Theory]
    [MemberData(nameof(ForbiddenNames))]
    public async Task An_entry_with_an_unexpected_name_or_a_path_outside_the_archive_is_rejected(string name)
    {
        var user = await factory.CreateSignedInUserAsync();
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage, files: [(name, "x"u8.ToArray())]);

        await AssertRejectedAsync(user, archive, "entrada no permitida");
    }

    [Fact]
    public async Task A_link_entry_is_rejected()
    {
        var user = await factory.CreateSignedInUserAsync();
        var target = "../../etc/passwd"u8.ToArray();
        var sha = ArchiveTestHelpers.Sha256(target);
        var archive = ArchiveTestHelpers.Rewrite(ArchiveTestHelpers.MinimalArchive(MapImage), new Dictionary<string, byte[]?>());
        using (var buffer = new MemoryStream())
        {
            buffer.Write(archive);
            using (var zip = new ZipArchive(buffer, ZipArchiveMode.Update, leaveOpen: true))
            {
                var link = zip.CreateEntry($"files/{sha}");
                link.ExternalAttributes = unchecked((int)(0xA1FFu << 16));
                using var stream = link.Open();
                stream.Write(target);
            }

            archive = buffer.ToArray();
        }

        await AssertRejectedAsync(user, archive, "enlace");
    }

    [Fact]
    public async Task A_compression_bomb_is_stopped_at_the_limit()
    {
        var user = await factory.CreateSignedInUserAsync();
        // 8 MB of zeros compress to a few kilobytes; the host allows 4 MB uncompressed.
        var bomb = new byte[8 * 1024 * 1024];
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage, files: [($"files/{ArchiveTestHelpers.Sha256(bomb)}", bomb)]);
        Assert.True(archive.Length < 1024 * 1024);

        await AssertRejectedAsync(user, archive, "demasiado grande");
    }

    [Fact]
    public async Task A_json_entry_larger_than_its_limit_is_rejected()
    {
        var user = await factory.CreateSignedInUserAsync();
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["padding"] = new string(' ', 2 * 1024 * 1024));

        await AssertRejectedAsync(user, archive, "demasiado grande");
    }

    [Fact]
    public async Task Json_nested_too_deep_is_rejected()
    {
        var user = await factory.CreateSignedInUserAsync();
        var deep = string.Concat(Enumerable.Repeat("[", 200)) + string.Concat(Enumerable.Repeat("]", 200));
        var archive = ArchiveTestHelpers.Rewrite(ArchiveTestHelpers.MinimalArchive(MapImage), new Dictionary<string, byte[]?>
        {
            ["campaign.json"] = Encoding.UTF8.GetBytes($"{{\"campaign\":{{\"name\":\"x\"}},\"deep\":{deep}}}"),
        });

        await AssertRejectedAsync(user, archive, "JSON");
    }

    [Fact]
    public async Task A_file_whose_hash_does_not_match_its_name_is_rejected()
    {
        var user = await factory.CreateSignedInUserAsync();
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage);
        var sha = ArchiveTestHelpers.Sha256(MapImage);
        var tampered = ArchiveTestHelpers.Rewrite(archive, new Dictionary<string, byte[]?> { [$"files/{sha}"] = ContentTestHelpers.Png(320, 200) });

        await AssertRejectedAsync(user, tampered, "hash");
    }

    [Fact]
    public async Task A_fake_image_is_rejected_by_its_bytes_whatever_its_name()
    {
        var user = await factory.CreateSignedInUserAsync();
        var script = "<script>alert('mapa')</script>"u8.ToArray();
        var archive = ArchiveTestHelpers.MinimalArchive(script);

        await AssertRejectedAsync(user, archive, "no es del tipo que dice ser");

        // A PNG signature with a broken header is not an image either.
        var broken = ContentTestHelpers.Png(640, 480)[..20];
        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(broken), "imagen");
    }

    [Fact]
    public async Task An_archive_with_too_many_entries_is_rejected()
    {
        var user = await factory.CreateSignedInUserAsync();
        var extra = Enumerable.Range(0, CampaignArchiveFormat.MaxEntries).Select(i => ($"system/s{i}.json", "{}"u8.ToArray()));
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage, files: extra);

        await AssertRejectedAsync(user, archive, "demasiadas entradas");
    }

    [Fact]
    public async Task An_archive_larger_than_the_configured_maximum_is_413()
    {
        var user = await factory.CreateSignedInUserAsync();
        var noise = RandomBytes(4 * 1024 * 1024);
        var before = await SnapshotAsync();

        var response = await user.Client.ImportArchiveAsync(noise, dryRun: true);

        Assert.Equal(HttpStatusCode.RequestEntityTooLarge, response.StatusCode);
        Assert.Equal(before, await SnapshotAsync());
    }

    [Fact]
    public async Task Something_that_is_not_an_archive_is_rejected()
    {
        var user = await factory.CreateSignedInUserAsync();

        await AssertRejectedAsync(user, "esto no es un zip"u8.ToArray(), "ZIP");
        await AssertRejectedAsync(user, ArchiveTestHelpers.Zip([("manifest.json", "{}"u8.ToArray())]), "campaign.json");
        await AssertRejectedAsync(
            user, ArchiveTestHelpers.MinimalArchive(MapImage, manifest: m => m["format"] = "otra-cosa"), "no es un archivo de campaña");
        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(MapImage, manifest: m => m["version"] = 99), "Versión");
    }

    [Fact]
    public async Task A_system_this_server_lacks_is_400()
    {
        var user = await factory.CreateSignedInUserAsync();
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage, manifest: m => m["systemId"] = "otro-sistema");

        var response = await user.Client.ImportArchiveAsync(archive, dryRun: true);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Contains("Este servidor no tiene el sistema «otro-sistema»", await response.Content.ReadAsStringAsync(), StringComparison.Ordinal);
    }

    [Fact]
    public async Task A_reference_to_something_outside_the_archive_is_rejected()
    {
        var user = await factory.CreateSignedInUserAsync();
        // A pin of a map of another campaign of this server: never resolved by its id.
        Guid foreignMap = Guid.Empty;
        await factory.WithDbAsync(async db => foreignMap = await db.Maps.Select(m => m.Id).FirstOrDefaultAsync());
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["tables"]!["mapPins"] = new JsonArray(new JsonObject
        {
            ["id"] = Guid.NewGuid(),
            ["mapId"] = foreignMap == Guid.Empty ? Guid.NewGuid() : foreignMap,
            ["title"] = "Fuera",
            ["icon"] = "place",
            ["visibility"] = "Players",
            ["x"] = 0.5,
            ["y"] = 0.5,
        }));

        await AssertRejectedAsync(user, archive, "broken reference");
    }

    [Fact]
    public async Task Bad_values_are_rejected_before_anything_is_written()
    {
        var user = await factory.CreateSignedInUserAsync();

        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["tables"]!["maps"]![0]!["visibility"] = "Todos"), "visibility");
        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["tables"]!["maps"]![0]!["name"] = new string('m', 5000)), "name");
        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["tables"]!["maps"]![0]!["name"] = null), "name");
        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["tables"]!["maps"]![0]!["name"] = "con\u0000nulo"), "name");
        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["files"]![0]!["kind"] = "AppRelease"), "tipo no válido");
        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["campaign"]!["name"] = ""), "nombre");
    }

    [Fact]
    public async Task Homebrew_items_cannot_become_catalog_items()
    {
        var user = await factory.CreateSignedInUserAsync();
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["tables"]!["itemTemplates"] = new JsonArray(new JsonObject
        {
            ["id"] = Guid.NewGuid(),
            ["index"] = "longsword",
            ["source"] = "srd",
            ["name"] = "Espada impostora",
            ["category"] = "Weapon",
            ["subcategory"] = "",
        }));

        var result = await user.Client.ImportArchiveOkAsync(archive);

        await factory.WithDbAsync(async db =>
        {
            var item = await db.ItemTemplates.SingleAsync(t => t.CampaignId == result.CampaignId);
            Assert.Equal(("homebrew", null), (item.Source, item.Index));
        });
    }

    [Fact]
    public async Task A_failure_while_saving_leaves_no_campaign_and_no_stored_files()
    {
        var user = await factory.CreateSignedInUserAsync();
        // Two lore entries with the same slug: the database refuses the save after the files are stored.
        JsonObject Lore(string title) => new()
        {
            ["id"] = Guid.NewGuid(),
            ["title"] = title,
            ["slug"] = "mismo-slug",
            ["category"] = "Place",
            ["contentMarkdown"] = "",
            ["visibility"] = "Players",
            ["createdByUserId"] = "u1",
            ["sortOrder"] = 0,
        };
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["tables"]!["lore"] = new JsonArray(Lore("Uno"), Lore("Dos")));
        var before = await SnapshotAsync();

        var response = await user.Client.ImportArchiveAsync(archive);

        Assert.False(response.IsSuccessStatusCode);
        Assert.Equal(before, await SnapshotAsync());
    }

    [Fact]
    public async Task A_deactivated_user_cannot_import()
    {
        var user = await factory.CreateSignedInUserAsync();
        await factory.SetUserActiveAsync(user.Id, false);

        var response = await user.Client.ImportArchiveAsync(ArchiveTestHelpers.MinimalArchive(MapImage), dryRun: true);

        Assert.True(response.StatusCode is HttpStatusCode.Forbidden or HttpStatusCode.Unauthorized);
    }

    private async Task AssertRejectedAsync(SignedInUser user, byte[] archive, string message)
    {
        var before = await SnapshotAsync();
        foreach (var dryRun in new[] { true, false })
        {
            var response = await user.Client.ImportArchiveAsync(archive, dryRun);
            var body = await response.Content.ReadAsStringAsync();
            Assert.True(response.StatusCode == HttpStatusCode.BadRequest, $"{(int)response.StatusCode}: {body}");
            Assert.Contains(message, body, StringComparison.OrdinalIgnoreCase);
        }

        Assert.Equal(before, await SnapshotAsync());
    }

    /// <summary>Campaigns, stored file rows and files on disk: what an import could leave behind.</summary>
    private async Task<(int Campaigns, int FileRows, int FilesOnDisk)> SnapshotAsync()
    {
        var campaigns = 0;
        var files = 0;
        await factory.WithDbAsync(async db =>
        {
            campaigns = await db.Campaigns.CountAsync();
            files = await db.StoredFiles.CountAsync();
        });
        var onDisk = Directory.Exists(factory.FilesRoot)
            ? Directory.EnumerateFiles(factory.FilesRoot, "*", SearchOption.AllDirectories).Count(p => !p.Contains(".dataprotection", StringComparison.Ordinal))
            : 0;
        return (campaigns, files, onDisk);
    }

    private static byte[] RandomBytes(int length)
    {
        var bytes = new byte[length];
        Random.Shared.NextBytes(bytes);
        return bytes;
    }
}
