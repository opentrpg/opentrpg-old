using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Realtime;
using OpenTrpg.Core.Application.Abstractions;
using Microsoft.AspNetCore.SignalR;
using Microsoft.AspNetCore.SignalR.Client;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;

namespace OpenTrpg.Core.Api.Tests.Realtime;

public sealed partial class RealtimeTests
{
    [Fact]
    public async Task Connecting_without_a_token_fails_with_401()
    {
        var connection = BuildConnection(token: null);

        var exception = await Assert.ThrowsAsync<HttpRequestException>(() => connection.StartAsync());

        Assert.Equal(HttpStatusCode.Unauthorized, exception.StatusCode);
        await connection.DisposeAsync();
    }

    [Fact]
    public async Task The_access_token_query_parameter_is_only_accepted_on_the_hub_paths()
    {
        var user = await factory.CreateSignedInUserAsync();
        var token = user.Client.DefaultRequestHeaders.Authorization!.Parameter!;
        var anonymous = factory.CreateClient();

        var hub = await anonymous.PostAsync($"/hubs/campaign/negotiate?negotiateVersion=1&access_token={token}", null);
        var api = await anonymous.GetAsync($"/api/v1/auth/me?access_token={token}");

        Assert.Equal(HttpStatusCode.OK, hub.StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, api.StatusCode);
    }

    [Fact]
    public async Task The_sixth_connection_of_a_user_is_refused()
    {
        var user = await factory.CreateSignedInUserAsync();
        var open = new List<HubConnection>();
        try
        {
            for (var i = 0; i < 5; i++)
            {
                open.Add(await ConnectAsync(user));
            }

            var status = await user.Client.GetFromJsonAsync<RealtimeStatusDto>("/api/v1/realtime/status");
            Assert.Equal((5, "LongPolling"), (status!.Connections, status.Transport));

            await using var sixth = BuildConnection(user.Client.DefaultRequestHeaders.Authorization!.Parameter);
            var closed = new TaskCompletionSource<Exception?>(TaskCreationOptions.RunContinuationsAsynchronously);
            sixth.Closed += e =>
            {
                closed.TrySetResult(e);
                return Task.CompletedTask;
            };

            Exception? error;
            try
            {
                await sixth.StartAsync();
                error = await closed.Task.WaitAsync(EventTimeout);
            }
            catch (Exception e) when (e is not TimeoutException)
            {
                error = e;
            }

            Assert.Contains("Too many open connections.", error?.Message);
            Assert.Equal(5, (await user.Client.GetFromJsonAsync<RealtimeStatusDto>("/api/v1/realtime/status"))!.Connections);
        }
        finally
        {
            foreach (var connection in open)
            {
                await connection.DisposeAsync();
            }
        }

        await WaitUntilAsync(async () => (await user.Client.GetFromJsonAsync<RealtimeStatusDto>("/api/v1/realtime/status"))!.Connections == 0);
        Assert.Null((await user.Client.GetFromJsonAsync<RealtimeStatusDto>("/api/v1/realtime/status"))!.Transport);
    }

    [Fact]
    public async Task A_removed_member_stops_receiving_the_campaign_events()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        await using var playerConnection = await ConnectAsync(s.Player);
        await using var dmConnection = await ConnectAsync(s.Dm);
        var playerEvents = new List<CampaignEvent>();
        playerConnection.On<CampaignEvent>("campaignEvent", e => { lock (playerEvents) { playerEvents.Add(e); } });
        var removed = Expect(playerConnection, CampaignEventTypes.MembershipRemoved);
        var dmStash = Expect(dmConnection, CampaignEventTypes.PartyStashUpdated);
        await playerConnection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null);
        await dmConnection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null);

        Assert.Equal(HttpStatusCode.NoContent, (await s.Owner.Client.DeleteAsync($"/api/v1/campaigns/{s.CampaignId}/members/{s.Player.Id}")).StatusCode);
        Assert.Equal(s.CampaignId, (await removed.WaitAsync(EventTimeout)).CampaignId);

        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/stash/money", new { delta = 5 })).StatusCode);
        await dmStash.WaitAsync(EventTimeout);
        await Task.Delay(TimeSpan.FromMilliseconds(500));

        lock (playerEvents)
        {
            Assert.DoesNotContain(playerEvents, e => e.Type == CampaignEventTypes.PartyStashUpdated);
        }

        var rejoin = await Assert.ThrowsAsync<HubException>(() => playerConnection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null));
        Assert.Contains("You do not belong to this campaign.", rejoin.Message);
    }

    [Fact]
    public async Task Deactivating_a_user_closes_their_connections_and_refuses_new_ones()
    {
        var user = await factory.CreateSignedInUserAsync();
        var admin = await factory.CreateAdminClientAsync();
        await using var connection = await ConnectAsync(user);
        var closed = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        connection.Closed += _ =>
        {
            closed.TrySetResult();
            return Task.CompletedTask;
        };

        Assert.Equal(HttpStatusCode.OK, (await admin.PatchAsJsonAsync($"/api/v1/admin/users/{user.Id}", new { isActive = false })).StatusCode);

        await closed.Task.WaitAsync(EventTimeout);
        await using var again = BuildConnection(user.Client.DefaultRequestHeaders.Authorization!.Parameter);
        var refused = new TaskCompletionSource<Exception?>(TaskCreationOptions.RunContinuationsAsynchronously);
        again.Closed += e =>
        {
            refused.TrySetResult(e);
            return Task.CompletedTask;
        };
        Exception? error;
        try
        {
            await again.StartAsync();
            error = await refused.Task.WaitAsync(EventTimeout);
        }
        catch (Exception e) when (e is not TimeoutException)
        {
            error = e;
        }

        Assert.Contains("The account is deactivated.", error?.Message);
    }
}
