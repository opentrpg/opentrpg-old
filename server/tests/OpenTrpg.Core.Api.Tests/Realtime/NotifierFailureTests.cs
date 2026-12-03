using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Realtime;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http.Connections;
using Microsoft.AspNetCore.SignalR.Client;
using Microsoft.AspNetCore.SignalR;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Logging;

namespace OpenTrpg.Core.Api.Tests.Realtime;

public sealed class NotifierFailureTests(BrokenHubApiFactory factory) : IClassFixture<BrokenHubApiFactory>
{
    [Fact]
    public async Task A_failed_notification_is_logged_and_the_change_is_kept()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        await using var connection = new HubConnectionBuilder()
            .WithUrl(new Uri(factory.Server.BaseAddress, "hubs/campaign"), options =>
            {
                options.HttpMessageHandlerFactory = _ => factory.Server.CreateHandler();
                options.Transports = HttpTransportType.LongPolling;
                options.AccessTokenProvider = () => Task.FromResult(s.Dm.Client.DefaultRequestHeaders.Authorization!.Parameter);
            })
            .Build();
        await connection.StartAsync();
        await connection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null);

        var response = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/stash/money", new { delta = 25 });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Contains(factory.Logs.Entries, e => e.Level == LogLevel.Warning && e.Message.Contains("party.stash.updated", StringComparison.Ordinal));
    }
}

public sealed class BrokenHubApiFactory : ApiFactory
{
    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        base.ConfigureWebHost(builder);
        builder.ConfigureTestServices(services =>
        {
            services.RemoveAll<IHubContext<CampaignHub>>();
            services.AddSingleton<IHubContext<CampaignHub>, BrokenHubContext>();
        });
    }

    private sealed class BrokenHubContext : IHubContext<CampaignHub>
    {
        public IHubClients Clients { get; } = new BrokenClients();

        public IGroupManager Groups => throw new NotSupportedException();
    }

    private sealed class BrokenClients : IHubClients
    {
        private static readonly IClientProxy Proxy = new BrokenProxy();

        public IClientProxy All => Proxy;

        public IClientProxy AllExcept(IReadOnlyList<string> excludedConnectionIds) => Proxy;

        public IClientProxy Client(string connectionId) => Proxy;

        public IClientProxy Clients(IReadOnlyList<string> connectionIds) => Proxy;

        public IClientProxy Group(string groupName) => Proxy;

        public IClientProxy GroupExcept(string groupName, IReadOnlyList<string> excludedConnectionIds) => Proxy;

        public IClientProxy Groups(IReadOnlyList<string> groupNames) => Proxy;

        public IClientProxy User(string userId) => Proxy;

        public IClientProxy Users(IReadOnlyList<string> userIds) => Proxy;
    }

    private sealed class BrokenProxy : IClientProxy
    {
        public Task SendCoreAsync(string method, object?[] args, CancellationToken cancellationToken = default) =>
            throw new InvalidOperationException("Transport down.");
    }
}
