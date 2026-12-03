using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Files;
using Microsoft.AspNetCore.Http.Features;
using Microsoft.AspNetCore.Server.Kestrel.Core;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed partial class FileEndpointsTests
{
    [Theory]
    [InlineData("MapImage")]
    [InlineData("Portrait")]
    [InlineData("LoreAttachment")]
    public async Task Upload_rejects_content_that_is_not_an_image_whatever_the_declared_type(string kind)
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var character = await scenario.Player.CreateCharacterAsync(scenario.CampaignId);
        var characterId = kind == "Portrait" ? character.Id : (Guid?)null;
        var campaignId = kind == "Portrait" ? (Guid?)null : scenario.CampaignId;

        var text = await scenario.Dm.Client.UploadAsync("hola"u8.ToArray(), kind, campaignId, characterId, "nota.png", "image/png");
        var script = await scenario.Dm.Client.UploadAsync("<script>alert(1)</script>"u8.ToArray(), kind, campaignId, characterId, "x.html", "text/html");

        Assert.Equal(HttpStatusCode.BadRequest, text.StatusCode);
        Assert.True((await text.ReadProblemAsync()).HasFieldError("file"));
        Assert.Equal(HttpStatusCode.BadRequest, script.StatusCode);
    }

    [Fact]
    public async Task Upload_rejects_a_type_that_the_kind_does_not_allow()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var admin = await factory.CreateAdminClientAsync();

        var pdfAsMap = await scenario.Dm.Client.UploadAsync(Pdf(), "MapImage", scenario.CampaignId, contentType: "application/pdf");
        var imageAsLibrary = await admin.UploadAsync(Png(), "LibraryDocument", contentType: "image/png");
        var pdfAsRelease = await admin.UploadAsync(Pdf(), "AppRelease", contentType: "application/pdf");

        Assert.Equal(HttpStatusCode.BadRequest, pdfAsMap.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, imageAsLibrary.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, pdfAsRelease.StatusCode);
    }

    [Fact]
    public async Task Upload_rejects_a_corrupt_image_an_empty_file_and_an_unknown_kind()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var corrupt = Png(0, 0);

        var zeroSize = await scenario.Dm.Client.UploadAsync(corrupt, "MapImage", scenario.CampaignId);
        var empty = await scenario.Dm.Client.UploadAsync([], "MapImage", scenario.CampaignId);
        var unknownKind = await scenario.Dm.Client.UploadAsync(Png(), "Avatar", scenario.CampaignId);
        var missingKind = await scenario.Dm.Client.UploadAsync(Png(), string.Empty, scenario.CampaignId);

        Assert.Equal(HttpStatusCode.BadRequest, zeroSize.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, empty.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, unknownKind.StatusCode);
        Assert.True((await unknownKind.ReadProblemAsync()).HasFieldError("kind"));
        Assert.Equal(HttpStatusCode.BadRequest, missingKind.StatusCode);
    }

    [Fact]
    public async Task Upload_without_a_file_or_with_a_bad_campaign_id_is_rejected()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        using var noFile = new MultipartFormDataContent { { new StringContent("MapImage"), "kind" } };
        using var badCampaign = new MultipartFormDataContent
        {
            { new ByteArrayContent(Png()), "file", "a.png" },
            { new StringContent("MapImage"), "kind" },
            { new StringContent("not-a-guid"), "campaignId" },
        };
        using var json = JsonContent.Create(new { kind = "MapImage" });

        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PostAsync("/api/v1/files", noFile)).StatusCode);
        var bad = await scenario.Dm.Client.PostAsync("/api/v1/files", badCampaign);
        Assert.Equal(HttpStatusCode.BadRequest, bad.StatusCode);
        Assert.True((await bad.ReadProblemAsync()).HasFieldError("campaignId"));
        Assert.Equal(HttpStatusCode.UnsupportedMediaType, (await scenario.Dm.Client.PostAsync("/api/v1/files", json)).StatusCode);

        var withoutCampaign = await scenario.Dm.Client.UploadAsync(Png(), "MapImage");
        Assert.Equal(HttpStatusCode.BadRequest, withoutCampaign.StatusCode);
        Assert.True((await withoutCampaign.ReadProblemAsync()).HasFieldError("campaignId"));
    }

    [Fact]
    public async Task Upload_over_the_limit_is_a_413()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();

        var over = await scenario.Dm.Client.UploadAsync(Png(padding: Megabyte), "MapImage", scenario.CampaignId);
        var wayOver = await scenario.Dm.Client.UploadAsync(Png(padding: 3 * Megabyte), "MapImage", scenario.CampaignId);
        var atLimit = await scenario.Dm.Client.UploadAsync(Png(padding: Megabyte - 200), "MapImage", scenario.CampaignId);

        Assert.Equal(HttpStatusCode.RequestEntityTooLarge, over.StatusCode);
        Assert.Equal(HttpStatusCode.RequestEntityTooLarge, wayOver.StatusCode);
        Assert.Equal("application/problem+json", wayOver.Content.Headers.ContentType?.MediaType);
        Assert.Equal(HttpStatusCode.Created, atLimit.StatusCode);
    }

    [Fact]
    public void Kestrel_and_multipart_limits_follow_the_configured_maximum_upload_size()
    {
        var expected = ContentApiFactory.LimitMegabytes * Megabyte + Api.Endpoints.FileEndpoints.MultipartOverheadBytes;

        Assert.Equal(expected, factory.Services.GetRequiredService<IOptions<KestrelServerOptions>>().Value.Limits.MaxRequestBodySize);
        Assert.Equal(expected, factory.Services.GetRequiredService<IOptions<FormOptions>>().Value.MultipartBodyLengthLimit);
    }
}
