using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Maps;
using Microsoft.EntityFrameworkCore;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Content;

/// <summary>The fog of war of a map (ADR 0011). Maps of the tests are 640 × 480, so masks are 4:3.</summary>
public sealed class MapFogEndpointsTests(ContentApiFactory factory) : IClassFixture<ContentApiFactory>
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

        // The client revalidates its cached copy with the ETag.
        var revalidate = new HttpRequestMessage(HttpMethod.Get, fogUrl);
        revalidate.Headers.IfNoneMatch.Add(new EntityTagHeaderValue($"\"fog-{first}\""));
        Assert.Equal(HttpStatusCode.NotModified, (await scenario.Player.Client.SendAsync(revalidate)).StatusCode);

        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Outsider.Client.GetAsync(fogUrl)).StatusCode);

        var second = (await (await scenario.Dm.Client.PutAsync(fogUrl, PngBody(FogPng(32, 24)))).Content.ReadFromJsonAsync<MapFogVersionDto>())!.FogVersion;
        Assert.True(second > first);

        // Removing the fog shows everything; adding it again never reuses an old version.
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

        // A player cannot read the fog of a map they cannot see.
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

        // Within the 2 % tolerance (65 × 48 is 1.6 % wider than 4:3).
        Assert.Equal(HttpStatusCode.OK, (await scenario.Dm.Client.PutAsync(fogUrl, PngBody(FogPng(65, 48)))).StatusCode);
    }

    [Fact]
    public async Task If_match_with_an_old_revision_is_refused_with_412()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        var fogUrl = $"/api/v1/maps/{map.Id}/fog";

        // No fog yet: nothing can match a tag.
        Assert.Equal(HttpStatusCode.PreconditionFailed, (await PutFogAsync(scenario.Dm, fogUrl, FogPng(8, 6), "*")).StatusCode);

        var first = await PutFogAsync(scenario.Dm, fogUrl, FogPng(8, 6));
        var tag = first.Headers.ETag!.Tag;

        var second = await PutFogAsync(scenario.Dm, fogUrl, FogPng(8, 6), tag);
        Assert.Equal(HttpStatusCode.OK, second.StatusCode);

        // Someone else saved in between: the old tag no longer holds and nothing changes.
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

        // Left half covered just at the threshold (140), right half almost covered (139).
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
