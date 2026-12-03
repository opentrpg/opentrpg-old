using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Maps;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed class MapCoveredStartTests(ContentApiFactory factory) : IClassFixture<ContentApiFactory>
{
    private static async Task<int> PutFogAsync(SignedInUser dm, MapDto map, int version, byte[] png)
    {
        var request = new HttpRequestMessage(HttpMethod.Put, $"/api/v1/maps/{map.Id}/fog") { Content = new ByteArrayContent(png) };
        request.Content.Headers.ContentType = new MediaTypeHeaderValue("image/png");
        request.Headers.TryAddWithoutValidation("If-Match", MapFogETag.For(version));
        var response = await dm.Client.SendAsync(request);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<MapFogVersionDto>())!.FogVersion;
    }

    private static async Task<List<string>> PinsPlayersSeeAsync(CampaignScenario s, MapDto map) =>
        (await s.Player.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{map.Id}"))!.Pins.Select(p => p.Title).ToList();

    [Fact]
    public async Task A_new_map_starts_fully_covered_unless_the_dm_asks_otherwise()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var file = await s.Dm.UploadOkAsync(Png(1200, 600), "MapImage", s.CampaignId);
        var response = await s.Dm.Client.PostAsJsonAsync($"{s.Url}/maps", new { name = "Cripta", fileId = file.Id, visibility = "Players" });
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var map = (await response.Content.ReadFromJsonAsync<MapDto>())!;
        Assert.NotNull(map.FogVersion);
        await s.Dm.CreatePinAsync(map.Id, "Altar", x: 0.5, y: 0.5);

        var fog = await s.Player.Client.GetAsync($"/api/v1/maps/{map.Id}/fog");
        Assert.Equal(HttpStatusCode.OK, fog.StatusCode);
        Assert.Equal(MapFogETag.For(map.FogVersion!.Value), fog.Headers.ETag?.Tag);
        var mask = FogMask.Decode(await fog.Content.ReadAsByteArrayAsync());
        Assert.Equal((1024, 512), (mask.Width, mask.Height));
        Assert.True(mask.MatchesAspectOf(map.WidthPx, map.HeightPx));
        for (var y = 0; y < mask.Height; y += 7)
        {
            for (var x = 0; x < mask.Width; x += 7)
            {
                Assert.Equal(255, mask[x, y]);
            }
        }

        Assert.Empty(await PinsPlayersSeeAsync(s, map));
        Assert.Single((await s.Dm.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{map.Id}"))!.Pins);
        Assert.Equal(map.FogVersion, (await s.Player.Client.GetFromJsonAsync<List<MapSummaryDto>>($"{s.Url}/maps"))!.Single().FogVersion);

        var open = await s.Dm.CreateMapAsync(s.CampaignId, "Plaza", startCovered: false);
        Assert.Null(open.FogVersion);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Player.Client.GetAsync($"/api/v1/maps/{open.Id}/fog")).StatusCode);
    }

    [Fact]
    public async Task A_revealed_rectangle_shows_players_only_what_lies_inside_it()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var map = await s.Dm.CreateMapAsync(s.CampaignId, startCovered: true);
        await s.Dm.CreatePinAsync(map.Id, "Dentro", x: 0.3, y: 0.3);
        await s.Dm.CreatePinAsync(map.Id, "Fuera", x: 0.8, y: 0.8);

        var revealed = FogPng(64, 48, (x, y) => !(x is >= 12 and < 32 && y is >= 9 and < 24));
        var version = await PutFogAsync(s.Dm, map, map.FogVersion!.Value, revealed);

        Assert.True(version > map.FogVersion);
        Assert.Equal(["Dentro"], await PinsPlayersSeeAsync(s, map));
        Assert.Equal(revealed, await s.Player.Client.GetByteArrayAsync($"/api/v1/maps/{map.Id}/fog"));
    }

    [Fact]
    public async Task Covering_everything_again_hides_the_whole_map_from_players()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var map = await s.Dm.CreateMapAsync(s.CampaignId, startCovered: true);
        await s.Dm.CreatePinAsync(map.Id, "Puerta", x: 0.5, y: 0.5);
        var open = await PutFogAsync(s.Dm, map, map.FogVersion!.Value, FogPng(64, 48, (_, _) => false));
        Assert.Equal(["Puerta"], await PinsPlayersSeeAsync(s, map));

        var covered = await PutFogAsync(s.Dm, map, open, FogPng(64, 48));

        Assert.True(covered > open);
        Assert.Empty(await PinsPlayersSeeAsync(s, map));
        Assert.Equal(covered, (await s.Player.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{map.Id}"))!.FogVersion);
    }
}
