using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Maps;
using Microsoft.EntityFrameworkCore;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed partial class MapFogEndpointsTests
{
    [Fact]
    public async Task If_match_with_an_old_revision_is_refused_with_412()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        var fogUrl = $"/api/v1/maps/{map.Id}/fog";

        Assert.Equal(HttpStatusCode.PreconditionFailed, (await PutFogAsync(scenario.Dm, fogUrl, FogPng(8, 6), "*")).StatusCode);

        var first = await PutFogAsync(scenario.Dm, fogUrl, FogPng(8, 6));
        var tag = first.Headers.ETag!.Tag;

        var second = await PutFogAsync(scenario.Dm, fogUrl, FogPng(8, 6), tag);
        Assert.Equal(HttpStatusCode.OK, second.StatusCode);

        var stale = await PutFogAsync(scenario.Dm, fogUrl, FogPng(16, 12), tag);
        Assert.Equal(HttpStatusCode.PreconditionFailed, stale.StatusCode);
        var download = await scenario.Dm.Client.GetAsync(fogUrl);
        Assert.Equal(second.Headers.ETag!.Tag, download.Headers.ETag!.Tag);
        Assert.Equal(FogPng(8, 6), await download.Content.ReadAsByteArrayAsync());

        Assert.Equal(HttpStatusCode.OK, (await PutFogAsync(scenario.Dm, fogUrl, FogPng(8, 6), $"\"other\", W/{download.Headers.ETag.Tag}")).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await PutFogAsync(scenario.Dm, fogUrl, FogPng(8, 6), "*")).StatusCode);
    }

    [Fact]
    public async Task Players_do_not_receive_the_pins_under_the_fog_and_dms_do()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        var mapUrl = $"/api/v1/maps/{map.Id}";

        await scenario.Dm.CreatePinAsync(map.Id, "Cueva", x: 0.25, y: 0.5);
        await scenario.Dm.CreatePinAsync(map.Id, "Borde oculto", x: 0.499, y: 0.99);
        await scenario.Dm.CreatePinAsync(map.Id, "Borde visible", x: 0.5, y: 0.0);
        await scenario.Dm.CreatePinAsync(map.Id, "Pueblo", x: 1.0, y: 1.0);
        var mask = RealPng(64, 48, (x, _) => x < 32 ? (byte)140 : (byte)139);
        Assert.Equal(HttpStatusCode.OK, (await scenario.Dm.Client.PutAsync($"{mapUrl}/fog", PngBody(mask))).StatusCode);

        var playerView = await scenario.Player.Client.GetFromJsonAsync<MapDto>(mapUrl);
        var dmView = await scenario.Dm.Client.GetFromJsonAsync<MapDto>(mapUrl);
        Assert.Equal(["Borde visible", "Pueblo"], playerView!.Pins.Select(p => p.Title));
        Assert.Equal(4, dmView!.Pins.Count);

        Assert.Equal(HttpStatusCode.NoContent, (await scenario.Dm.Client.DeleteAsync($"{mapUrl}/fog")).StatusCode);
        Assert.Equal(4, (await scenario.Player.Client.GetFromJsonAsync<MapDto>(mapUrl))!.Pins.Count);
    }

    [Fact]
    public void The_decoder_undoes_the_five_png_filters()
    {
        var random = new Random(36);
        var pixels = new byte[37, 23];
        for (var x = 0; x < 37; x++)
        {
            for (var y = 0; y < 23; y++)
            {
                pixels[x, y] = (byte)random.Next(256);
            }
        }

        var mask = FogMask.Decode(RealPng(37, 23, (x, y) => pixels[x, y]));

        Assert.Equal((37, 23), (mask.Width, mask.Height));
        for (var x = 0; x < 37; x++)
        {
            for (var y = 0; y < 23; y++)
            {
                Assert.Equal(pixels[x, y], mask[x, y]);
            }
        }

        Assert.Equal(pixels[36, 22], mask.CoverageAt(1, 1));
        Assert.Equal(pixels[18, 11], mask.CoverageAt(0.5, 0.5));
    }

    [Fact]
    public async Task Deleting_a_map_deletes_its_fog()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        Assert.Equal(HttpStatusCode.OK, (await scenario.Dm.Client.PutAsync($"/api/v1/maps/{map.Id}/fog", PngBody(FogPng(16, 12)))).StatusCode);

        Assert.Equal(HttpStatusCode.NoContent, (await scenario.Dm.Client.DeleteAsync($"/api/v1/maps/{map.Id}")).StatusCode);

        var left = -1;
        await factory.WithDbAsync(async db => left = await db.MapFogs.CountAsync(f => f.MapId == map.Id));
        Assert.Equal(0, left);
    }
}
