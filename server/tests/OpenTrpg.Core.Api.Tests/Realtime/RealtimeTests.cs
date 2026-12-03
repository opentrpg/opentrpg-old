using OpenTrpg.Core.Application.Activity;
using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Realtime;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Abstractions;
using Microsoft.AspNetCore.Http.Connections;
using Microsoft.AspNetCore.SignalR;
using Microsoft.AspNetCore.SignalR.Client;
using OpenTrpg.Systems.Dnd5e.Application;

namespace OpenTrpg.Core.Api.Tests.Realtime;

public sealed partial class RealtimeTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    private static readonly TimeSpan EventTimeout = TimeSpan.FromSeconds(15);

    [Fact]
    public async Task A_member_joins_their_campaign_but_not_another_one()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateCampaignScenarioAsync();
        await using var connection = await ConnectAsync(s.Player);

        await connection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null);
        var exception = await Assert.ThrowsAsync<HubException>(() => connection.InvokeAsync<long>("JoinCampaign", other.CampaignId, null));
        await connection.InvokeAsync("LeaveCampaign", s.CampaignId);

        Assert.Contains("You do not belong to this campaign.", exception.Message);
    }

    [Fact]
    public async Task The_player_receives_the_secret_message_sent_by_the_dm()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId);
        await using var connection = await ConnectAsync(s.Player);
        var received = Expect(connection, CampaignEventTypes.MessageReceived);
        await connection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null);

        var response = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/messages", new { characterIds = new[] { hero.Id }, body = "Psst." });
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);

        var e = await received.WaitAsync(EventTimeout);
        Assert.Equal((s.CampaignId, (Guid?)hero.Id), (e.CampaignId, e.CharacterId));
        Assert.NotNull(e.EntityId);
    }

    [Fact]
    public async Task The_dm_sees_the_rolls_and_abilities_of_the_players_live()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId);
        await using var dmConnection = await ConnectAsync(s.Dm);
        var received = Expect(dmConnection, CampaignEventTypes.ActivityLogged);
        var url = $"/api/v1/campaigns/{s.CampaignId}/activity";

        var roll = await s.Player.Client.PostAsJsonAsync(url, new { characterId = hero.Id, kind = "roll", title = "Ataque: Greatsword", detail = "18" });
        Assert.Equal(HttpStatusCode.NoContent, roll.StatusCode);
        var e = await received.WaitAsync(EventTimeout);
        Assert.Equal((s.CampaignId, (Guid?)hero.Id), (e.CampaignId, e.CharacterId));

        await s.Player.Client.PostAsJsonAsync(url, new { characterId = hero.Id, kind = "ability", title = "Furia" });
        var feed = await s.Dm.Client.GetFromJsonAsync<List<ActivityEntry>>(url);
        Assert.Equal(["Furia", "Ataque: Greatsword"], feed!.Select(x => x.Title));
        Assert.Equal((hero.Name, "18", e.EntityId), (feed[1].CharacterName, feed[1].Detail, (Guid?)feed[1].Id));

        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.GetAsync(url)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await s.Dm.Client.PostAsJsonAsync(url, new { characterId = hero.Id, kind = "roll", title = "Salvación" })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync(url, new { characterId = hero.Id, kind = "nope", title = "x" })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Outsider.Client.PostAsJsonAsync(url, new { kind = "roll", title = "x" })).StatusCode);
    }

    [Fact]
    public async Task Messages_only_reach_their_recipient()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId);
        await using var dmConnection = await ConnectAsync(s.Dm);
        await using var playerConnection = await ConnectAsync(s.Player);
        var dmEvents = new List<CampaignEvent>();
        dmConnection.On<CampaignEvent>("campaignEvent", e => { lock (dmEvents) { dmEvents.Add(e); } });
        var received = Expect(playerConnection, CampaignEventTypes.MessageReceived);
        await dmConnection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null);
        await playerConnection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null);

        await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/messages", new { characterIds = new[] { hero.Id }, body = "Solo para ti." });
        await received.WaitAsync(EventTimeout);

        lock (dmEvents)
        {
            Assert.DoesNotContain(dmEvents, e => e.Type == CampaignEventTypes.MessageReceived);
        }
    }

    [Fact]
    public async Task A_forced_rest_reaches_the_campaign()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        await using var connection = await ConnectAsync(s.Player);
        var rest = Expect(connection, Dnd5eEventTypes.PartyRest);
        await connection.InvokeAsync<long>("JoinCampaign", s.CampaignId, null);

        var response = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/rest", new { kind = "long" });
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);

        var e = await rest.WaitAsync(EventTimeout);
        Assert.Equal((s.CampaignId, (Guid?)null, (Guid?)null), (e.CampaignId, e.CharacterId, e.EntityId));
    }

    private static async Task WaitUntilAsync(Func<Task<bool>> condition)
    {
        var deadline = DateTime.UtcNow + EventTimeout;
        while (!await condition())
        {
            Assert.True(DateTime.UtcNow < deadline, "The condition was not met in time.");
            await Task.Delay(50);
        }
    }

    private static Task<CampaignEvent> Expect(HubConnection connection, string type)
    {
        var source = new TaskCompletionSource<CampaignEvent>(TaskCreationOptions.RunContinuationsAsynchronously);
        connection.On<CampaignEvent>("campaignEvent", e =>
        {
            if (e.Type == type)
            {
                source.TrySetResult(e);
            }
        });
        return source.Task;
    }

    private async Task<HubConnection> ConnectAsync(SignedInUser user)
    {
        var before = await ConnectionCountAsync(user);
        var connection = BuildConnection(user.Client.DefaultRequestHeaders.Authorization!.Parameter);
        await connection.StartAsync();
        await WaitUntilAsync(async () => await ConnectionCountAsync(user) > before);
        return connection;
    }

    private static async Task<int> ConnectionCountAsync(SignedInUser user) =>
        (await user.Client.GetFromJsonAsync<RealtimeStatusDto>("/api/v1/realtime/status"))!.Connections;

    private HubConnection BuildConnection(string? token) =>
        new HubConnectionBuilder()
            .WithUrl(new Uri(factory.Server.BaseAddress, "hubs/campaign"), options =>
            {
                options.HttpMessageHandlerFactory = _ => factory.Server.CreateHandler();
                options.Transports = HttpTransportType.LongPolling;
                if (token is not null)
                {
                    options.AccessTokenProvider = () => Task.FromResult<string?>(token);
                }
            })
            .Build();
}
