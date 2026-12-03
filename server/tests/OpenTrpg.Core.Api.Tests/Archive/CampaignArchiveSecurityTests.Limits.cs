using System.Net;
using System.Text;
using OpenTrpg.Core.Api.Tests.Content;
using OpenTrpg.Core.Application.Archive;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests.Archive;

public partial class CampaignArchiveSecurityTests
{
    [Fact]
    public async Task A_compression_bomb_is_stopped_at_the_limit()
    {
        var user = await factory.CreateSignedInUserAsync();
        var bomb = new byte[8 * 1024 * 1024];
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage, files: [($"files/{ArchiveTestHelpers.Sha256(bomb)}", bomb)]);
        Assert.True(archive.Length < 1024 * 1024);

        await AssertRejectedAsync(user, archive, "too large");
    }

    [Fact]
    public async Task A_json_entry_larger_than_its_limit_is_rejected()
    {
        var user = await factory.CreateSignedInUserAsync();
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["padding"] = new string(' ', 2 * 1024 * 1024));

        await AssertRejectedAsync(user, archive, "too large");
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

        await AssertRejectedAsync(user, archive, "not of the type it claims to be");

        var broken = ContentTestHelpers.Png(640, 480)[..20];
        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(broken), "image");
    }

    [Fact]
    public async Task An_archive_with_too_many_entries_is_rejected()
    {
        var user = await factory.CreateSignedInUserAsync();
        var extra = Enumerable.Range(0, CampaignArchiveFormat.MaxEntries).Select(i => ($"system/s{i}.json", "{}"u8.ToArray()));
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage, files: extra);

        await AssertRejectedAsync(user, archive, "too many entries");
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
            user, ArchiveTestHelpers.MinimalArchive(MapImage, manifest: m => m["format"] = "otra-cosa"), "not an OpenTRPG campaign archive");
        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(MapImage, manifest: m => m["version"] = 99), "version");
        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(MapImage, manifest: m => m["version"] = 1), "version");
    }
}
