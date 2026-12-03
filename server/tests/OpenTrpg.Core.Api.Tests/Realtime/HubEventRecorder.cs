using System.Net.Http.Json;
using OpenTrpg.Core.Api.Realtime;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http.Connections;
using Microsoft.AspNetCore.SignalR.Client;

namespace OpenTrpg.Core.Api.Tests.Realtime;

public sealed class ReplayApiFactory : ApiFactory
{
    public const int ReplayEvents = 4;

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        base.ConfigureWebHost(builder);
        builder.UseSetting("Realtime:ReplayEvents", ReplayEvents.ToString(System.Globalization.CultureInfo.InvariantCulture));
    }
}

public sealed class HubEventRecorder : IAsyncDisposable
{
    private static readonly TimeSpan Timeout = TimeSpan.FromSeconds(15);
    private readonly List<HubEvent> _events = [];

    private HubEventRecorder(HubConnection connection)
    {
        Connection = connection;
        connection.On<HubEvent>("campaignEvent", e =>
        {
            lock (_events)
            {
                _events.Add(e);
            }
        });
    }

    public HubConnection Connection { get; }

    public IReadOnlyList<HubEvent> Events
    {
        get
        {
            lock (_events)
            {
                return [.. _events];
            }
        }
    }

    public static async Task<HubEventRecorder> ConnectAsync(ApiFactory factory, SignedInUser user)
    {
        var token = user.Client.DefaultRequestHeaders.Authorization!.Parameter;
        var before = await ConnectionsAsync(user);
        var connection = new HubConnectionBuilder()
            .WithUrl(new Uri(factory.Server.BaseAddress, "hubs/campaign"), options =>
            {
                options.HttpMessageHandlerFactory = _ => factory.Server.CreateHandler();
                options.Transports = HttpTransportType.LongPolling;
                options.AccessTokenProvider = () => Task.FromResult(token);
            })
            .Build();
        var recorder = new HubEventRecorder(connection);
        await connection.StartAsync();
        await WaitAsync(async () => await ConnectionsAsync(user) > before);
        return recorder;
    }

    public Task<long> JoinAsync(Guid campaignId, long? lastSeq = null) =>
        Connection.InvokeAsync<long>("JoinCampaign", campaignId, lastSeq);

    public Task<IReadOnlyList<HubEvent>> WaitForAsync(int count) => WaitForAsync(_ => true, count);

    public async Task<IReadOnlyList<HubEvent>> WaitForAsync(Func<HubEvent, bool> match, int count)
    {
        await WaitAsync(() => Task.FromResult(Events.Count(match) >= count));
        return Events.Where(match).ToList();
    }

    public static async Task WaitAsync(Func<Task<bool>> condition)
    {
        var deadline = DateTime.UtcNow + Timeout;
        while (!await condition())
        {
            Assert.True(DateTime.UtcNow < deadline, "The condition was not met in time.");
            await Task.Delay(50);
        }
    }

    public ValueTask DisposeAsync() => Connection.DisposeAsync();

    private static async Task<int> ConnectionsAsync(SignedInUser user) =>
        (await user.Client.GetFromJsonAsync<RealtimeStatusDto>("/api/v1/realtime/status"))!.Connections;
}
