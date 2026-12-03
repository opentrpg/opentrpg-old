using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests.Content;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Messages;

namespace OpenTrpg.Core.Api.Tests.Messages;

public sealed class MessageReadEventTests(MapEventsApiFactory factory) : IClassFixture<MapEventsApiFactory>
{
    [Fact]
    public async Task The_first_read_tells_the_sender_and_a_repeated_read_does_not()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId);
        var sent = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/messages", new { characterIds = new[] { hero.Id }, body = "Psst." });
        var message = Assert.Single((await sent.Content.ReadFromJsonAsync<List<MessageDto>>())!);

        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsync($"/api/v1/messages/{message.Id}/read", null)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsync($"/api/v1/messages/{message.Id}/read", null)).StatusCode);

        var read = Assert.Single(factory.Notifier.Of(s.CampaignId, CampaignEventTypes.MessageRead));
        Assert.Equal((s.Dm.Id, hero.Id, message.Id), (read.UserId, read.Event.CharacterId, read.Event.EntityId));
    }
}
