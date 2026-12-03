using System.Net;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Archive;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests.Archive;

public partial class CampaignArchiveSecurityTests
{
    [Fact]
    public async Task A_system_this_server_lacks_is_400()
    {
        var user = await factory.CreateSignedInUserAsync();
        var archive = ArchiveTestHelpers.MinimalArchive(MapImage, manifest: m => m["systemId"] = "otro-sistema");

        var response = await user.Client.ImportArchiveAsync(archive, dryRun: true);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Contains("This server does not have the system «otro-sistema»", await response.Content.ReadAsStringAsync(), StringComparison.Ordinal);
    }

    [Fact]
    public async Task A_reference_to_something_outside_the_archive_is_rejected()
    {
        var user = await factory.CreateSignedInUserAsync();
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
        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["files"]![0]!["kind"] = "AppRelease"), "invalid kind");
        await AssertRejectedAsync(user, ArchiveTestHelpers.MinimalArchive(MapImage, campaign: c => c["campaign"]!["name"] = ""), "name must be");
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
}
