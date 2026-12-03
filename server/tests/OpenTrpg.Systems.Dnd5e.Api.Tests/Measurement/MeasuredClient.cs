using Microsoft.AspNetCore.Http.Connections;
using Microsoft.AspNetCore.SignalR.Client;
using OpenTrpg.Core.Api.Realtime;
using OpenTrpg.Core.Application.Abstractions;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed partial class MeasuredClient(MeasurementApiFactory factory, string name, string token, MeasurementLedger ledger, MeasurementMode mode) : IAsyncDisposable
{
    public const string Initial = "initial";
    private const int FrameMs = 16;
    private readonly Dictionary<string, Task<double>> _scheduled = [];
    private readonly Dictionary<string, (int Version, string Body)> _state = [];
    private readonly Dictionary<string, int> _versions = [];
    private readonly List<Task> _work = [];
    private double _lastEventAt;
    private HubConnection? _hub;

    public string Name => name;

    public required Guid CampaignId { get; init; }

    public required Guid UserId { get; init; }

    public Guid? CharacterId { get; init; }

    public required IReadOnlySet<Resource> Screen { get; init; }

    public long? LastSeq { get; set; }

    public HttpClient Http { get; } = Authorized(factory.CreateDefaultClient(new CountingHandler(name, ledger)), token);

    public async Task ConnectAsync()
    {
        _hub = new HubConnectionBuilder()
            .WithUrl(new Uri(factory.Server.BaseAddress, "hubs/campaign"), options =>
            {
                options.Transports = HttpTransportType.WebSockets;
                options.SkipNegotiation = true;
                options.WebSocketFactory = async (context, cancellationToken) =>
                {
                    var client = factory.Server.CreateWebSocketClient();
                    client.ConfigureRequest = r => r.Headers.Authorization = $"Bearer {token}";
                    return new CountingWebSocket(await client.ConnectAsync(context.Uri, cancellationToken), Name, ledger);
                };
            })
            .Build();
        _hub.On<HubEvent>("campaignEvent", OnEvent);
        await _hub.StartAsync();
        var current = await _hub.InvokeAsync<long>("JoinCampaign", CampaignId, LastSeq);
        LastSeq ??= current;
    }

    public async Task DisconnectAsync()
    {
        await _hub!.DisposeAsync();
        _hub = null;
    }

    public Task LoadAsync() =>
        Task.WhenAll(RefetchPolicy.FullRefresh.Append(new Invalidation(Resource.Activity)).Where(Applies).Select(i => Schedule(i, Initial)));

    public bool HasSettled(long? expectedSeq)
    {
        lock (_work)
        {
            return (expectedSeq is null || _hub is null || LastSeq >= expectedSeq) && _work.All(t => t.IsCompleted);
        }
    }

    public async ValueTask DisposeAsync()
    {
        if (_hub is not null)
        {
            await _hub.DisposeAsync();
        }

        Http.Dispose();
    }

    private static HttpClient Authorized(HttpClient client, string token)
    {
        client.DefaultRequestHeaders.Authorization = new("Bearer", token);
        return client;
    }

    private void OnEvent(HubEvent e)
    {
        var clock = ledger.Clock;
        var (segment, action, start) = (clock.Segment, clock.Action, clock.ActionStart);
        _lastEventAt = clock.Now;
        if (e.Type != HubEvent.SyncGap && LastSeq is { } last && e.Seq <= last)
        {
            ledger.Add(new EventSample(Name, segment, action, e.Type, _lastEventAt - start, true));
            return;
        }

        var gap = e.Type == HubEvent.SyncGap || (e.Prev is { } prev && LastSeq is { } previous && prev != previous);
        var invalidations = gap
            ? [.. RefetchPolicy.Invalidated(mode, e), .. RefetchPolicy.FullRefresh]
            : mode == MeasurementMode.Delta && e is { Type: CampaignEventTypes.CharacterUpdated, CharacterId: { } id, Delta: { } delta }
                ? Patched(id, delta)
                : RefetchPolicy.Invalidated(mode, e);
        var fetches = invalidations.Where(Applies).Select(i => Schedule(i, e.Type)).Distinct().ToList();
        var receivedAt = _lastEventAt;
        var done = Task.Run(async () =>
        {
            var times = await Task.WhenAll(fetches);
            var end = times.Length == 0 ? receivedAt : times.Max();
            ledger.Add(new EventSample(Name, segment, action, e.Type, end - start, false));
        });
        lock (_work)
        {
            _work.Add(done);
            LastSeq = e.Seq;
        }
    }

    private bool Applies(Invalidation invalidation) =>
        Screen.Contains(invalidation.Resource is Resource.CharacterLine ? Resource.CharacterList : invalidation.Resource)
        && (invalidation.Resource is not (Resource.CharacterDetail or Resource.Inventory)
            || (CharacterId is not null && (invalidation.CharacterId is null || invalidation.CharacterId == CharacterId)));

    private Task<double> Schedule(Invalidation invalidation, string trigger)
    {
        if (invalidation.Resource is Resource.CharacterList or Resource.CharacterLine)
        {
            return ScheduleList(invalidation.Resource is Resource.CharacterLine ? invalidation.CharacterId : null, trigger);
        }

        var path = RefetchPolicy.Path(invalidation.Resource, CampaignId, CharacterId);
        lock (_scheduled)
        {
            if (!_scheduled.TryGetValue(path, out var pending))
            {
                pending = FetchAsync(path, trigger);
                _scheduled[path] = pending;
            }

            return pending;
        }
    }

    private async Task<double> FetchAsync(string path, string trigger)
    {
        await Task.Delay(FrameMs);
        return await LoadAsync(path, trigger);
    }

    private async Task<double> LoadAsync(string path, string trigger)
    {
        int version;
        lock (_scheduled)
        {
            _scheduled.Remove(path);
            version = _versions[path] = _versions.GetValueOrDefault(path) + 1;
        }

        Loading(path, 1);
        var body = await GetAsync(path, trigger);
        lock (_state)
        {
            if (!_state.TryGetValue(path, out var held) || held.Version < version)
            {
                _state[path] = (version, body);
            }
        }

        Loading(path, -1);

        return ledger.Clock.Now;
    }

    private async Task<string> GetAsync(string path, string trigger)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, path);
        request.Options.Set(CountingHandler.Trigger, trigger);
        using var response = await Http.SendAsync(request);
        response.EnsureSuccessStatusCode();
        return await response.Content.ReadAsStringAsync();
    }
}
