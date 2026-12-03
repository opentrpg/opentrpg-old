using System.Net.Http.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Realtime;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Api.Tests.Realtime;
using OpenTrpg.Core.Application.Abstractions;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Realtime;

public sealed class DeltaApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public sealed partial class TrackingDeltaTests
{
    public sealed record DeltaTable(CampaignScenario S, SignedInUser Other, Guid Hero);

    private async Task<DeltaTable> TableAsync()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Lumen Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var hero = await ItemTestHelpers.ActiveFighterAsync(s.Player, s.Dm, s.CampaignId, "Brisa");
        await ItemTestHelpers.ActiveFighterAsync(other, s.Dm, s.CampaignId, "Corvo");
        return new DeltaTable(s, other, hero.Id);
    }

    private async Task<HubEventRecorder> JoinAsync(DeltaTable t, SignedInUser user)
    {
        var recorder = await HubEventRecorder.ConnectAsync(factory, user);
        await recorder.JoinAsync(t.S.CampaignId);
        return recorder;
    }

    private static async Task<HubEvent> DeltaAsync(HubEventRecorder recorder) =>
        (await recorder.WaitForAsync(e => e.Type == CampaignEventTypes.CharacterUpdated, 1)).Single();

    private static async Task<JsonObject> GetAsync(SignedInUser user, string url) =>
        JsonNode.Parse(await user.Client.GetStringAsync(url))!.AsObject();

    private static string LineUrl(DeltaTable t) => $"{t.S.Url}/characters/{t.Hero}";

    private static string PartyUrl(DeltaTable t) => $"/api/v1/systems/dnd5e/campaigns/{t.S.CampaignId}/party";

    private static async Task OkAsync(Task<HttpResponseMessage> call)
    {
        var response = await call;
        Assert.True(response.IsSuccessStatusCode, await response.Content.ReadAsStringAsync());
    }
}
