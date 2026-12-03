using System.IO.Compression;
using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests.Content;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests.Archive;

public partial class CampaignArchiveSecurityTests(SmallImportLimitsApiFactory factory) : IClassFixture<SmallImportLimitsApiFactory>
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

        await AssertRejectedAsync(user, archive, "disallowed entry");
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

        await AssertRejectedAsync(user, archive, "link");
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
