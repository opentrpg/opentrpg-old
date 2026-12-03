using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Application.Releases;
using OpenTrpg.Core.Domain.Files;
using OpenTrpg.Core.Api.Tests.Content;
using Microsoft.EntityFrameworkCore;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Releases;

public sealed partial class ReleaseEndpointsTests(ContentApiFactory factory) : IClassFixture<ContentApiFactory>
{
    [Fact]
    public async Task Latest_answers_204_when_no_release_was_published()
    {
        using var empty = new ApiFactory();

        var response = await empty.CreateClient().GetAsync("/api/v1/app/latest");

        Assert.Equal(HttpStatusCode.NoContent, response.StatusCode);
    }

    [Fact]
    public async Task Latest_returns_the_highest_build_number_to_anonymous_clients()
    {
        using var isolated = new ApiFactory();
        var admin = await isolated.CreateAdminClientAsync();
        await admin.PublishOkAsync("1.0.0", 5, "Primera");
        var newest = await admin.PublishOkAsync("1.2.0", 12, "Mejoras\nde la hoja", isMandatory: true, apk: ReleaseTestHelpers.ApkOfSize(1500));
        await admin.PublishOkAsync("1.1.0", 8, "Intermedia");

        var response = await isolated.CreateClient().GetAsync("/api/v1/app/latest");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var latest = (await response.Content.ReadFromJsonAsync<LatestReleaseDto>())!;
        Assert.Equal("1.2.0", latest.Version);
        Assert.Equal(12, latest.BuildNumber);
        Assert.Equal("Mejoras\nde la hoja", latest.Notes);
        Assert.True(latest.IsMandatory);
        Assert.Equal("/api/v1/app/download/12", latest.DownloadUrl);
        Assert.Equal(1500, latest.SizeBytes);
        Assert.Equal(newest.PublishedAt, latest.PublishedAt);

        using var json = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        foreach (var field in new[] { "version", "buildNumber", "notes", "isMandatory", "downloadUrl", "sizeBytes", "publishedAt" })
        {
            Assert.True(json.RootElement.TryGetProperty(field, out _), field);
        }
    }

    [Fact]
    public async Task Latest_has_empty_notes_and_is_not_mandatory_by_default()
    {
        using var isolated = new ApiFactory();
        var admin = await isolated.CreateAdminClientAsync();
        await admin.PublishOkAsync("0.9.0", 1);

        var latest = (await isolated.CreateClient().GetFromJsonAsync<LatestReleaseDto>("/api/v1/app/latest"))!;

        Assert.Equal(string.Empty, latest.Notes);
        Assert.False(latest.IsMandatory);
    }

    [Fact]
    public async Task Repeated_version_or_build_number_answers_409_and_stores_nothing()
    {
        using var isolated = new ApiFactory();
        var admin = await isolated.CreateAdminClientAsync();
        await admin.PublishOkAsync("2.0.0", 20);

        var sameVersion = await admin.PublishAsync(ReleaseTestHelpers.ApkOfSize(64), "2.0.0", 21);
        var sameBuild = await admin.PublishAsync(ReleaseTestHelpers.ApkOfSize(64), "2.0.1", 20);

        Assert.Equal(HttpStatusCode.Conflict, sameVersion.StatusCode);
        Assert.Equal(HttpStatusCode.Conflict, sameBuild.StatusCode);
        var releases = (await admin.GetFromJsonAsync<List<ReleaseDto>>("/api/v1/admin/releases"))!;
        Assert.Single(releases);
        Assert.Equal(1, await isolated.CountFilesAsync(FileKind.AppRelease));
    }

    [Fact]
    public async Task Invalid_metadata_or_file_answers_400()
    {
        var admin = await factory.CreateAdminClientAsync();

        var badVersion = await admin.PublishAsync(ReleaseTestHelpers.ApkOfSize(64), "1.2", 31);
        var badBuild = await admin.PublishAsync(ReleaseTestHelpers.ApkOfSize(64), "3.1.0", 0);
        var noFile = await admin.PublishAsync(null, "3.2.0", 32);
        var notAnApk = await admin.PublishAsync(Pdf(), "3.3.0", 33);

        Assert.Equal(HttpStatusCode.BadRequest, badVersion.StatusCode);
        Assert.True((await badVersion.ReadProblemAsync()).HasFieldError("version"));
        Assert.Equal(HttpStatusCode.BadRequest, badBuild.StatusCode);
        Assert.True((await badBuild.ReadProblemAsync()).HasFieldError("buildNumber"));
        Assert.Equal(HttpStatusCode.BadRequest, noFile.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, notAnApk.StatusCode);
        Assert.True((await notAnApk.ReadProblemAsync()).HasFieldError("file"));
    }

    [Fact]
    public async Task Oversized_apk_answers_413()
    {
        var admin = await factory.CreateAdminClientAsync();

        var response = await admin.PublishAsync(ReleaseTestHelpers.ApkOfSize((ContentApiFactory.LimitMegabytes * 1024 * 1024) + 10), "4.0.0", 40);

        Assert.Equal(HttpStatusCode.RequestEntityTooLarge, response.StatusCode);
    }
}
