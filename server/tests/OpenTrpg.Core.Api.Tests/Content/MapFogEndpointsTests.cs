using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Maps;
using Microsoft.EntityFrameworkCore;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed class MapFogEndpointsTests(ContentApiFactory factory) : IClassFixture<ContentApiFactory>
{
    private static ByteArrayContent PngBody(byte[] bytes, string contentType = "image/png")
    {
        var content = new ByteArrayContent(bytes);
        content.Headers.ContentType = new MediaTypeHeaderValue(contentType);
        return content;
    }

    [Fact]
    public async Task Dm_stores_a_fog_mask_that_members_who_see_the_map_download()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        var fogUrl = $"/api/v1/maps/{map.Id}/fog";
        Assert.Null(map.FogVersion);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Dm.Client.GetAsync(fogUrl)).StatusCode);

        var mask = Png(64, 48);
        var put = await scenario.Dm.Client.PutAsync(fogUrl, PngBody(mask));
        Assert.Equal(HttpStatusCode.OK, put.StatusCode);
        var first = (await put.Content.ReadFromJsonAsync<MapFogVersionDto>())!.FogVersion;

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

        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.GetAsync(fogUrl)).StatusCode);

        var second = (await (await scenario.Dm.Client.PutAsync(fogUrl, PngBody(Png(32, 32)))).Content.ReadFromJsonAsync<MapFogVersionDto>())!.FogVersion;
        Assert.True(second > first);

        // Removing the fog shows everything; adding it again never reuses an old version.
        Assert.Equal(HttpStatusCode.NoContent, (await scenario.Dm.Client.DeleteAsync(fogUrl)).StatusCode);
        Assert.Null((await scenario.Dm.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{map.Id}"))!.FogVersion);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Player.Client.GetAsync(fogUrl)).StatusCode);
        var third = (await (await scenario.Dm.Client.PutAsync(fogUrl, PngBody(mask))).Content.ReadFromJsonAsync<MapFogVersionDto>())!.FogVersion;
        Assert.True(third > second);
    }

    [Fact]
    public async Task Only_dms_change_the_fog_and_the_mask_is_validated()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        var hidden = await scenario.Dm.CreateMapAsync(scenario.CampaignId, "Oculto", "DmOnly");
        var fogUrl = $"/api/v1/maps/{map.Id}/fog";

        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.PutAsync(fogUrl, PngBody(Png(8, 8)))).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await scenario.Player.Client.DeleteAsync(fogUrl)).StatusCode);

        foreach (var bad in new[] { Jpeg(8, 8), "no es una imagen"u8.ToArray(), Array.Empty<byte>(), Png(5000, 10) })
        {
            var response = await scenario.Dm.Client.PutAsync(fogUrl, PngBody(bad));
            Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
            Assert.True((await response.ReadProblemAsync()).HasFieldError("fog"));
        }

        Assert.Equal(HttpStatusCode.RequestEntityTooLarge, (await scenario.Dm.Client.PutAsync(fogUrl, PngBody(Png(8, 8, padding: 2 * 1024 * 1024 + 1)))).StatusCode);
        Assert.Null((await scenario.Dm.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{map.Id}"))!.FogVersion);

        // A player cannot read the fog of a map they cannot see.
        var hiddenFog = $"/api/v1/maps/{hidden.Id}/fog";
        Assert.Equal(HttpStatusCode.OK, (await scenario.Dm.Client.PutAsync(hiddenFog, PngBody(Png(8, 8)))).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Player.Client.GetAsync(hiddenFog)).StatusCode);
    }

    [Fact]
    public async Task Deleting_a_map_deletes_its_fog()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        Assert.Equal(HttpStatusCode.OK, (await scenario.Dm.Client.PutAsync($"/api/v1/maps/{map.Id}/fog", PngBody(Png(16, 16)))).StatusCode);

        Assert.Equal(HttpStatusCode.NoContent, (await scenario.Dm.Client.DeleteAsync($"/api/v1/maps/{map.Id}")).StatusCode);

        var left = -1;
        await factory.WithDbAsync(async db => left = await db.MapFogs.CountAsync(f => f.MapId == map.Id));
        Assert.Equal(0, left);
    }
}
