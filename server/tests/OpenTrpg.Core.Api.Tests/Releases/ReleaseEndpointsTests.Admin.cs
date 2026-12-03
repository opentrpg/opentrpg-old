using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Releases;
using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Core.Domain.Sessions;
using OpenTrpg.Core.Api.Tests.Content;
using Microsoft.EntityFrameworkCore;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;
using static OpenTrpg.Core.Api.Tests.Sessions.SessionTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Releases;

public sealed partial class ReleaseEndpointsTests
{
    [Fact]
    public async Task A_file_uploaded_before_can_be_published_by_its_id_but_only_once()
    {
        using var isolated = new ApiFactory();
        var admin = await isolated.CreateAdminClientAsync();
        var apk = await admin.UploadOkAsync(ReleaseTestHelpers.ApkOfSize(200), "AppRelease", fileName: "dnd.apk");

        var first = await admin.PostAsJsonAsync("/api/v1/admin/releases", new { version = "5.0.0", buildNumber = 50, notes = "Por id", isMandatory = false, fileId = apk.Id });
        var again = await admin.PostAsJsonAsync("/api/v1/admin/releases", new { version = "5.0.1", buildNumber = 51, fileId = apk.Id });
        var missing = await admin.PostAsJsonAsync("/api/v1/admin/releases", new { version = "5.0.2", buildNumber = 52 });
        var pdf = await admin.UploadOkAsync(Pdf(), "LibraryDocument");
        var wrongKind = await admin.PostAsJsonAsync("/api/v1/admin/releases", new { version = "5.0.3", buildNumber = 53, fileId = pdf.Id });

        Assert.Equal(HttpStatusCode.Created, first.StatusCode);
        Assert.Equal(200, (await first.Content.ReadFromJsonAsync<ReleaseDto>())!.SizeBytes);
        Assert.Equal(HttpStatusCode.Conflict, again.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, missing.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, wrongKind.StatusCode);
        Assert.Equal("5.0.0", (await isolated.CreateClient().GetFromJsonAsync<LatestReleaseDto>("/api/v1/app/latest"))!.Version);
    }

    [Fact]
    public async Task Admin_endpoints_require_the_admin_role()
    {
        var admin = await factory.CreateAdminClientAsync();
        var release = await admin.PublishOkAsync("6.0.0", 60);
        var player = await factory.CreateSignedInUserAsync();
        var anonymous = factory.CreateClient();

        foreach (var (client, expected) in new[] { (player.Client, HttpStatusCode.Forbidden), (anonymous, HttpStatusCode.Unauthorized) })
        {
            Assert.Equal(expected, (await client.GetAsync("/api/v1/admin/releases")).StatusCode);
            Assert.Equal(expected, (await client.PublishAsync(ReleaseTestHelpers.ApkOfSize(64), "6.1.0", 61)).StatusCode);
            Assert.Equal(expected, (await client.DeleteAsync($"/api/v1/admin/releases/{release.Id}")).StatusCode);
            Assert.Equal(expected, (await client.GetAsync("/api/v1/admin/stats")).StatusCode);
        }

        Assert.Contains((await admin.GetFromJsonAsync<List<ReleaseDto>>("/api/v1/admin/releases"))!, r => r.Id == release.Id);
    }

    [Fact]
    public async Task The_apk_downloads_anonymously_with_the_apk_file_name_and_supports_ranges()
    {
        var admin = await factory.CreateAdminClientAsync();
        var apk = ReleaseTestHelpers.ApkOfSize(2048);
        var release = await admin.PublishOkAsync("7.1.0", 71, apk: apk);
        var anonymous = factory.CreateClient();

        var full = await anonymous.GetAsync(release.DownloadUrl);

        Assert.Equal(HttpStatusCode.OK, full.StatusCode);
        Assert.Equal("application/vnd.android.package-archive", full.Content.Headers.ContentType?.MediaType);
        Assert.Equal("attachment", full.Content.Headers.ContentDisposition?.DispositionType);
        Assert.Equal("opentrpg-7.1.0.apk", full.Content.Headers.ContentDisposition?.FileName);
        Assert.Equal(apk, await full.Content.ReadAsByteArrayAsync());

        var request = new HttpRequestMessage(HttpMethod.Get, release.DownloadUrl) { Headers = { Range = new RangeHeaderValue(10, 19) } };
        var partial = await anonymous.SendAsync(request);

        Assert.Equal(HttpStatusCode.PartialContent, partial.StatusCode);
        Assert.Equal(new ContentRangeHeaderValue(10, 19, 2048), partial.Content.Headers.ContentRange);
        Assert.Equal(apk[10..20], await partial.Content.ReadAsByteArrayAsync());

        Assert.Equal(HttpStatusCode.NotFound, (await anonymous.GetAsync("/api/v1/app/download/99999")).StatusCode);
    }

    [Fact]
    public async Task Deleting_a_release_removes_it_and_its_apk()
    {
        using var isolated = new ApiFactory();
        var admin = await isolated.CreateAdminClientAsync();
        var old = await admin.PublishOkAsync("8.0.0", 80);
        var newest = await admin.PublishOkAsync("8.1.0", 81);
        var anonymous = isolated.CreateClient();

        var delete = await admin.DeleteAsync($"/api/v1/admin/releases/{newest.Id}");

        Assert.Equal(HttpStatusCode.NoContent, delete.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await anonymous.GetAsync(newest.DownloadUrl)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await anonymous.GetAsync(old.DownloadUrl)).StatusCode);
        Assert.Equal(1, await isolated.CountFilesAsync(FileKind.AppRelease));
        Assert.Equal("8.0.0", (await anonymous.GetFromJsonAsync<LatestReleaseDto>("/api/v1/app/latest"))!.Version);
        Assert.Equal(HttpStatusCode.NotFound, (await admin.DeleteAsync($"/api/v1/admin/releases/{newest.Id}")).StatusCode);

        await admin.DeleteAsync($"/api/v1/admin/releases/{old.Id}");
        Assert.Equal(HttpStatusCode.NoContent, (await anonymous.GetAsync("/api/v1/app/latest")).StatusCode);
    }

    [Fact]
    public async Task Admin_lists_releases_newest_build_first()
    {
        using var isolated = new ApiFactory();
        var admin = await isolated.CreateAdminClientAsync();
        await admin.PublishOkAsync("1.0.0", 1);
        await admin.PublishOkAsync("1.0.2", 3);
        await admin.PublishOkAsync("1.0.1", 2);

        var releases = (await admin.GetFromJsonAsync<List<ReleaseDto>>("/api/v1/admin/releases"))!;

        Assert.Equal([3, 2, 1], releases.Select(r => r.BuildNumber));
    }

    [Fact]
    public async Task Stats_count_users_campaigns_sessions_files_and_the_latest_release()
    {
        using var isolated = new ApiFactory();
        var admin = await isolated.CreateAdminClientAsync();
        var owner = await isolated.CreateSignedInUserAsync();
        var inactive = await isolated.CreateSignedInUserAsync();
        await isolated.SetUserActiveAsync(inactive.Id, false);
        var campaign = await owner.CreateCampaignAsync();

        await owner.CreateSessionAsync(campaign.Id, "Próxima", FromNow(TimeSpan.FromDays(2)));
        var cancelled = await owner.CreateSessionAsync(campaign.Id, "Cancelada", FromNow(TimeSpan.FromDays(4)));
        var forgotten = await owner.CreateSessionAsync(campaign.Id, "Olvidada", FromNow(TimeSpan.FromDays(5)));
        await isolated.WithDbAsync(async db =>
        {
            var now = DateTimeOffset.UtcNow;
            (await db.GameSessions.SingleAsync(s => s.Id == cancelled.Id)).SetStatus(SessionStatus.Cancelled, now);
            (await db.GameSessions.SingleAsync(s => s.Id == forgotten.Id)).Reschedule(now.AddDays(-1), now);
            await db.SaveChangesAsync();
        });

        var apk = ReleaseTestHelpers.ApkOfSize(300);
        await admin.PublishOkAsync("9.0.0", 90, apk: apk);
        var newest = await admin.PublishOkAsync("9.1.0", 91, apk: ReleaseTestHelpers.ApkOfSize(500));
        await admin.UploadOkAsync(Pdf(), "LibraryDocument");

        var response = await admin.GetAsync("/api/v1/admin/stats");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var stats = (await response.Content.ReadFromJsonAsync<AdminStatsDto>())!;
        Assert.Matches(@"^\d+\.\d+\.\d+$", stats.ApiVersion);
        Assert.Equal(new StatsUsersDto(Total: 3, Active: 2), stats.Users);
        Assert.Equal(1, stats.Campaigns);
        Assert.Equal(0, stats.Characters);
        Assert.Equal(1, stats.ScheduledSessions);
        Assert.Equal(new StatsFilesDto(Count: 3, TotalBytes: 300 + 500 + Pdf().Length), stats.Files);
        Assert.Equal(new StatsLatestReleaseDto("9.1.0", 91, newest.PublishedAt), stats.LatestRelease);
    }

    [Fact]
    public async Task Stats_of_an_empty_instance_have_no_latest_release()
    {
        using var isolated = new ApiFactory();
        var admin = await isolated.CreateAdminClientAsync();

        var stats = (await admin.GetFromJsonAsync<AdminStatsDto>("/api/v1/admin/stats"))!;

        Assert.Null(stats.LatestRelease);
        Assert.Equal(new StatsFilesDto(0, 0), stats.Files);
        Assert.Equal(1, stats.Users.Total);
    }
}
