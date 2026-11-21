using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Abstractions;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using static OpenTrpg.Core.Api.Tests.Content.ContentTestHelpers;

namespace OpenTrpg.Core.Api.Tests.Content;

/// <summary><c>map.updated</c> and <c>map.fog.updated</c> (ADR 0006, ADR 0011), recorded instead of sent over SignalR.</summary>
public sealed class MapEventsTests(MapEventsApiFactory factory) : IClassFixture<MapEventsApiFactory>
{
    private static ByteArrayContent PngBody(byte[] bytes)
    {
        var content = new ByteArrayContent(bytes);
        content.Headers.ContentType = new MediaTypeHeaderValue("image/png");
        return content;
    }

    [Fact]
    public async Task Every_change_of_a_visible_map_reaches_the_whole_campaign()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var map = await s.Dm.CreateMapAsync(s.CampaignId);
        var mapUrl = $"/api/v1/maps/{map.Id}";
        var pin = await s.Dm.CreatePinAsync(map.Id);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PatchAsJsonAsync($"{mapUrl}/pins/{pin.Id}", new { labelOffsetX = 0.1 })).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await s.Dm.Client.DeleteAsync($"{mapUrl}/pins/{pin.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PatchAsJsonAsync(mapUrl, new { name = "Otro" })).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PutAsync($"{mapUrl}/fog", PngBody(FogPng(8, 6)))).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await s.Dm.Client.DeleteAsync($"{mapUrl}/fog")).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await s.Dm.Client.DeleteAsync(mapUrl)).StatusCode);

        var events = factory.Notifier.For(s.CampaignId);
        Assert.All(events, e => Assert.Null(e.UserId));
        Assert.All(events, e => Assert.Equal(map.Id, e.Event.EntityId));
        Assert.Equal(
            [
                CampaignEventTypes.MapUpdated, // create map
                CampaignEventTypes.MapUpdated, // create pin
                CampaignEventTypes.MapUpdated, // move its label
                CampaignEventTypes.MapUpdated, // delete pin
                CampaignEventTypes.MapUpdated, // rename map
                CampaignEventTypes.MapFogUpdated,
                CampaignEventTypes.MapFogUpdated,
                CampaignEventTypes.MapUpdated, // delete map
            ],
            events.Select(e => e.Event.Type));
    }

    [Fact]
    public async Task Changes_players_cannot_see_only_reach_the_dms()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hidden = await s.Dm.CreateMapAsync(s.CampaignId, "Guarida", "DmOnly");
        await s.Dm.CreatePinAsync(hidden.Id);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PutAsync($"/api/v1/maps/{hidden.Id}/fog", PngBody(FogPng(8, 6)))).StatusCode);

        var visible = await s.Dm.CreateMapAsync(s.CampaignId, "Región");
        await s.Dm.CreatePinAsync(visible.Id, "Secreto", visibility: "DmOnly");

        var dms = new HashSet<Guid?> { s.Owner.Id, s.Dm.Id };
        var hiddenEvents = factory.Notifier.For(s.CampaignId).Where(e => e.Event.EntityId == hidden.Id).ToList();
        Assert.Equal(6, hiddenEvents.Count); // three events, each to the Owner and the DM
        Assert.All(hiddenEvents, e => Assert.Contains(e.UserId, dms));
        Assert.Contains(hiddenEvents, e => e.Event.Type == CampaignEventTypes.MapFogUpdated);

        var secretPin = factory.Notifier.For(s.CampaignId).Where(e => e.Event.EntityId == visible.Id).Skip(1).ToList();
        Assert.Equal(2, secretPin.Count);
        Assert.All(secretPin, e => Assert.Contains(e.UserId, dms));

        // Revealing the hidden map tells the players too, and so does hiding it again.
        factory.Notifier.Clear(s.CampaignId);
        await s.Dm.Client.PatchAsJsonAsync($"/api/v1/maps/{hidden.Id}", new { visibility = "Players" });
        await s.Dm.Client.PatchAsJsonAsync($"/api/v1/maps/{hidden.Id}", new { visibility = "DmOnly" });
        Assert.All(factory.Notifier.For(s.CampaignId), e => Assert.Null(e.UserId));
        Assert.Equal(2, factory.Notifier.For(s.CampaignId).Count);
    }

    [Fact]
    public async Task Failed_changes_publish_nothing()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var map = await s.Dm.CreateMapAsync(s.CampaignId);
        factory.Notifier.Clear(s.CampaignId);

        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.PutAsync($"/api/v1/maps/{map.Id}/fog", PngBody(FogPng(8, 6)))).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.PutAsync($"/api/v1/maps/{map.Id}/fog", PngBody(FogPng(8, 8)))).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await s.Dm.Client.DeleteAsync($"/api/v1/maps/{map.Id}/fog")).StatusCode); // there was none

        Assert.Empty(factory.Notifier.For(s.CampaignId));
    }
}

/// <summary>API host that records the campaign events instead of sending them (<see cref="RecordingCampaignNotifier.For"/> returns the map events only).</summary>
public sealed class MapEventsApiFactory : ApiFactory
{
    public RecordingCampaignNotifier Notifier { get; } = new();

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        base.ConfigureWebHost(builder);
        builder.ConfigureTestServices(services =>
        {
            services.RemoveAll<ICampaignNotifier>();
            services.AddSingleton<ICampaignNotifier>(Notifier);
        });
    }
}

public sealed record RecordedEvent(Guid? UserId, CampaignEvent Event);

public sealed class RecordingCampaignNotifier : ICampaignNotifier
{
    private readonly List<RecordedEvent> _events = [];

    public IReadOnlyList<RecordedEvent> For(Guid campaignId)
    {
        lock (_events)
        {
            return _events.Where(e => e.Event.CampaignId == campaignId && e.Event.Type.StartsWith("map.", StringComparison.Ordinal)).ToList();
        }
    }

    public void Clear(Guid campaignId)
    {
        lock (_events)
        {
            _events.RemoveAll(e => e.Event.CampaignId == campaignId);
        }
    }

    public Task NotifyAsync(CampaignEvent e, CancellationToken cancellationToken = default)
    {
        lock (_events)
        {
            _events.Add(new RecordedEvent(null, e));
        }

        return Task.CompletedTask;
    }

    public Task NotifyUserAsync(Guid userId, CampaignEvent e, CancellationToken cancellationToken = default)
    {
        lock (_events)
        {
            _events.Add(new RecordedEvent(userId, e));
        }

        return Task.CompletedTask;
    }
}
