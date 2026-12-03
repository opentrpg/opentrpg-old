using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Maps;
using Microsoft.EntityFrameworkCore;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed partial class MapFogEndpointsTests(ContentApiFactory factory) : IClassFixture<ContentApiFactory>
{
    private static ByteArrayContent PngBody(byte[] bytes, string contentType = "image/png")
    {
        var content = new ByteArrayContent(bytes);
        content.Headers.ContentType = new MediaTypeHeaderValue(contentType);
        return content;
    }

    private static Task<HttpResponseMessage> PutFogAsync(SignedInUser user, string url, byte[] png, string? ifMatch = null)
    {
        var request = new HttpRequestMessage(HttpMethod.Put, url) { Content = PngBody(png) };
        if (ifMatch is not null)
        {
            request.Headers.TryAddWithoutValidation("If-Match", ifMatch);
        }

        return user.Client.SendAsync(request);
    }

    [Fact]
    public async Task Dm_stores_a_fog_mask_that_members_who_see_the_map_download()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        var fogUrl = $"/api/v1/maps/{map.Id}/fog";
        Assert.Null(map.FogVersion);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Dm.Client.GetAsync(fogUrl)).StatusCode);

        var mask = FogPng(64, 48);
        var put = await scenario.Dm.Client.PutAsync(fogUrl, PngBody(mask));
        Assert.Equal(HttpStatusCode.OK, put.StatusCode);
        var first = (await put.Content.ReadFromJsonAsync<MapFogVersionDto>())!.FogVersion;
        Assert.Equal($"\"fog-{first}\"", put.Headers.ETag?.Tag);

        Assert.Equal(first, (await scenario.Dm.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{map.Id}"))!.FogVersion);
        Assert.Equal(first, (await scenario.Player.Client.GetFromJsonAsync<List<MapSummaryDto>>($"{scenario.Url}/maps"))!.Single().FogVersion);
        foreach (var member in new[] { scenario.Dm, scenario.Player })
        {
            var download = await member.Client.GetAsync(fogUrl);
            Assert.Equal(HttpStatusCode.OK, download.StatusCode);
            Assert.Equal("image/png", download.Content.Headers.ContentType?.MediaType);
            Assert.Equal(mask, await download.Content.ReadAsByteArrayAsync());
            Assert.Equal($"\"fog-{first}\"", download.Headers.ETag?.Tag);
        }

        var revalidate = new HttpRequestMessage(HttpMethod.Get, fogUrl);
        revalidate.Headers.IfNoneMatch.Add(new EntityTagHeaderValue($"\"fog-{first}\""));
        Assert.Equal(HttpStatusCode.NotModified, (await scenario.Player.Client.SendAsync(revalidate)).StatusCode);

        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.GetAsync(fogUrl)).StatusCode);

        var second = (await (await scenario.Dm.Client.PutAsync(fogUrl, PngBody(FogPng(32, 24)))).Content.ReadFromJsonAsync<MapFogVersionDto>())!.FogVersion;
        Assert.True(second > first);

        Assert.Equal(HttpStatusCode.NoContent, (await scenario.Dm.Client.DeleteAsync(fogUrl)).StatusCode);
        Assert.Null((await scenario.Dm.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{map.Id}"))!.FogVersion);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Player.Client.GetAsync(fogUrl)).StatusCode);
        var third = (await (await scenario.Dm.Client.PutAsync(fogUrl, PngBody(mask))).Content.ReadFromJsonAsync<MapFogVersionDto>())!.FogVersion;
        Assert.True(third > second);
    }

    [Fact]
    public async Task Only_dms_change_the_fog()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        var hidden = await scenario.Dm.CreateMapAsync(scenario.CampaignId, "Oculto", "DmOnly");
        var fogUrl = $"/api/v1/maps/{map.Id}/fog";

        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.PutAsync(fogUrl, PngBody(FogPng(8, 6)))).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.DeleteAsync(fogUrl)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.PutAsync(fogUrl, PngBody(FogPng(8, 6)))).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await scenario.Owner.Client.PutAsync(fogUrl, PngBody(FogPng(8, 6)))).StatusCode);

        var hiddenFog = $"/api/v1/maps/{hidden.Id}/fog";
        Assert.Equal(HttpStatusCode.OK, (await scenario.Dm.Client.PutAsync(hiddenFog, PngBody(FogPng(8, 6)))).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Player.Client.GetAsync(hiddenFog)).StatusCode);
    }

    [Fact]
    public async Task Only_8_bit_grayscale_png_with_the_aspect_of_the_map_is_accepted()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        var fogUrl = $"/api/v1/maps/{map.Id}/fog";

        var bad = new Dictionary<string, byte[]>
        {
            ["jpeg"] = Jpeg(64, 48),
            ["texto"] = "no es una imagen"u8.ToArray(),
            ["vacío"] = [],
            ["rgba"] = RealPng(64, 48, (_, _) => 255, colorType: 6),
            ["rgb sin datos"] = Png(64, 48),
            ["entrelazado"] = RealPng(64, 48, (_, _) => 255, interlace: 1),
            ["cuadrado"] = FogPng(64, 64),
            ["fuera de tolerancia"] = FogPng(67, 48),
            ["demasiado grande"] = FogPng(4100, 3075),
            ["truncado"] = FogPng(64, 48)[..60],
        };
        foreach (var (name, bytes) in bad)
        {
            var response = await scenario.Dm.Client.PutAsync(fogUrl, PngBody(bytes));
            Assert.True(response.StatusCode == HttpStatusCode.BadRequest, $"{name}: {response.StatusCode}");
            Assert.True((await response.ReadProblemAsync()).HasFieldError("fog"), name);
        }

        Assert.Equal(HttpStatusCode.RequestEntityTooLarge, (await scenario.Dm.Client.PutAsync(fogUrl, PngBody(Png(8, 8, padding: 2 * 1024 * 1024 + 1)))).StatusCode);
        Assert.Null((await scenario.Dm.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{map.Id}"))!.FogVersion);

        Assert.Equal(HttpStatusCode.OK, (await scenario.Dm.Client.PutAsync(fogUrl, PngBody(FogPng(65, 48)))).StatusCode);
    }
}
