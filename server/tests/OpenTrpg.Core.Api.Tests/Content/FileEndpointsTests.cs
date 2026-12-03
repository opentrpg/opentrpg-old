using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Files;
using Microsoft.AspNetCore.Server.Kestrel.Core;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed partial class FileEndpointsTests(ContentApiFactory factory) : IClassFixture<ContentApiFactory>
{
    private const int Megabyte = 1024 * 1024;

    [Fact]
    public async Task Dm_uploads_an_image_and_every_member_downloads_it_with_cache_headers()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var bytes = Png(100, 50, padding: 200);

        var response = await scenario.Dm.Client.UploadAsync(bytes, "MapImage", scenario.CampaignId, fileName: "..\\secret/mapa.png", contentType: "image/png");

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var stored = (await response.Content.ReadFromJsonAsync<StoredFileDto>())!;
        Assert.Equal("mapa.png", stored.FileName);
        Assert.Equal("image/png", stored.ContentType);
        Assert.Equal(bytes.Length, stored.SizeBytes);
        Assert.Equal($"/api/v1/files/{stored.Id}", stored.Url);
        Assert.Equal(stored.Url, response.Headers.Location?.OriginalString);

        foreach (var member in new[] { scenario.Owner, scenario.Dm, scenario.Player })
        {
            var download = await member.Client.GetAsync(stored.Url);
            Assert.Equal(HttpStatusCode.OK, download.StatusCode);
            Assert.Equal("image/png", download.Content.Headers.ContentType?.MediaType);
            Assert.Equal(bytes, await download.Content.ReadAsByteArrayAsync());
            Assert.NotNull(download.Headers.ETag);
            Assert.Equal(TimeSpan.FromDays(1), download.Headers.CacheControl?.MaxAge);
            Assert.True(download.Headers.CacheControl?.Private);
        }
    }

    [Fact]
    public async Task Stored_bytes_live_under_year_and_month_folders_and_the_hash_matches()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var bytes = Png(8, 8, padding: 50);

        var stored = await scenario.Dm.UploadOkAsync(bytes, "MapImage", scenario.CampaignId);

        var today = DateTime.UtcNow;
        var folder = Path.Combine(factory.FilesRoot, today.ToString("yyyy"), today.ToString("MM"));
        var path = Directory.GetFiles(folder, $"{stored.Id}.png").Single();
        Assert.Equal(bytes, await File.ReadAllBytesAsync(path));

        var download = await scenario.Dm.Client.GetAsync(stored.Url);
        Assert.Equal($"\"{Convert.ToHexStringLower(System.Security.Cryptography.SHA256.HashData(bytes))}\"", download.Headers.ETag?.Tag);
    }

    [Fact]
    public async Task Download_with_range_answers_206_and_a_matching_etag_answers_304()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var bytes = Png(10, 10, padding: 500);
        var stored = await scenario.Dm.UploadOkAsync(bytes, "MapImage", scenario.CampaignId);

        var request = new HttpRequestMessage(HttpMethod.Get, stored.Url) { Headers = { Range = new RangeHeaderValue(0, 9) } };
        var partial = await scenario.Player.Client.SendAsync(request);

        Assert.Equal(HttpStatusCode.PartialContent, partial.StatusCode);
        Assert.Equal(10, (await partial.Content.ReadAsByteArrayAsync()).Length);
        Assert.Equal(bytes.Length, partial.Content.Headers.ContentRange?.Length);
        Assert.Equal("bytes", partial.Headers.AcceptRanges.Single());

        var full = await scenario.Player.Client.GetAsync(stored.Url);
        var conditional = new HttpRequestMessage(HttpMethod.Get, stored.Url) { Headers = { IfNoneMatch = { full.Headers.ETag! } } };
        Assert.Equal(HttpStatusCode.NotModified, (await scenario.Player.Client.SendAsync(conditional)).StatusCode);
    }

    [Fact]
    public async Task Players_and_outsiders_cannot_upload_campaign_files()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        foreach (var kind in new[] { "MapImage", "LoreAttachment" })
        {
            Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.UploadAsync(Png(), kind, scenario.CampaignId)).StatusCode);
            Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.UploadAsync(Png(), kind, scenario.CampaignId)).StatusCode);
            Assert.Equal(HttpStatusCode.Created, (await scenario.Owner.Client.UploadAsync(Png(), kind, scenario.CampaignId)).StatusCode);
        }

        var anonymous = factory.CreateClient();
        Assert.Equal(HttpStatusCode.Unauthorized, (await anonymous.UploadAsync(Png(), "MapImage", scenario.CampaignId)).StatusCode);
    }

    [Fact]
    public async Task Only_admins_upload_library_documents_and_app_releases()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var admin = await factory.CreateAdminClientAsync();

        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Owner.Client.UploadAsync(Pdf(), "LibraryDocument")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Dm.Client.UploadAsync(Apk(), "AppRelease")).StatusCode);

        var pdf = await admin.UploadOkAsync(Pdf(), "LibraryDocument");
        var apk = await admin.UploadOkAsync(Apk(), "AppRelease");
        Assert.Equal("application/pdf", pdf.ContentType);
        Assert.Equal("application/vnd.android.package-archive", apk.ContentType);
    }

    [Fact]
    public async Task Global_files_download_for_any_user_and_campaign_files_only_for_members()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var admin = await factory.CreateAdminClientAsync();
        var global = await admin.UploadOkAsync(Pdf(), "LibraryDocument");
        var campaignFile = await scenario.Dm.UploadOkAsync(Png(), "MapImage", scenario.CampaignId);

        Assert.Equal(HttpStatusCode.OK, (await scenario.Outsider.Client.GetAsync(global.Url)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.GetAsync(campaignFile.Url)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.GetAsync($"/api/v1/files/{Guid.NewGuid()}")).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await factory.CreateClient().GetAsync(global.Url)).StatusCode);
    }
}
