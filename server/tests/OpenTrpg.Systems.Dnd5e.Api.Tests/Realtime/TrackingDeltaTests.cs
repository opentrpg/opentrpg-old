using System.Net.Http.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Realtime;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Api.Tests.Realtime;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Realtime;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Realtime;

public sealed partial class TrackingDeltaTests(DeltaApiFactory factory) : IClassFixture<DeltaApiFactory>
{
    private static readonly string[] SharedKeys = ["base", "version"];

    [Fact]
    public async Task Hit_points_reach_the_owner_and_the_dm_in_full_and_other_players_only_as_a_version()
    {
        var t = await TableAsync();
        await using var dm = await JoinAsync(t, t.S.Dm);
        await using var owner = await JoinAsync(t, t.S.Player);
        await using var other = await JoinAsync(t, t.Other);
        var sheet = await GetAsync(t.S.Player, ItemTestHelpers.CharacterUrl(t.Hero));
        var line = await GetAsync(t.Other, LineUrl(t));

        await OkAsync(t.S.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(t.Hero)}/combat", new { hitPointsCurrent = 17 }));

        var full = (await DeltaAsync(owner)).Delta!;
        Assert.True(JsonNode.DeepEquals(full, (await DeltaAsync(dm)).Delta));
        Assert.Equal(sheet["version"]!.GetValue<int>(), full["base"]!.GetValue<int>());
        Assert.Equal(17, full["hitPointsCurrent"]!.GetValue<int>());
        var shared = (await DeltaAsync(other)).Delta!;
        Assert.Equal(SharedKeys, shared.Select(p => p.Key).Order());
        Dnd5eDeltaPatch.Detail(sheet, full);
        Dnd5eDeltaPatch.Line(line, shared);
        Assert.True(JsonNode.DeepEquals(await GetAsync(t.S.Player, ItemTestHelpers.CharacterUrl(t.Hero)), sheet));
        Assert.True(JsonNode.DeepEquals(await GetAsync(t.Other, LineUrl(t)), line));
    }

    [Fact]
    public async Task A_resource_use_patches_every_computed_use_of_the_sheet()
    {
        var t = await TableAsync();
        await using var owner = await JoinAsync(t, t.S.Player);
        var sheet = await GetAsync(t.S.Player, ItemTestHelpers.CharacterUrl(t.Hero));
        var secondWind = sheet["resources"]!.AsArray().Single(r => r!["key"]!.GetValue<string>() == "second-wind")!["id"]!.GetValue<Guid>();

        await OkAsync(t.S.Player.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(t.Hero)}/resources/{secondWind}/spend", null));

        var delta = (await DeltaAsync(owner)).Delta!;
        var change = Assert.Single(delta["resources"]!.AsArray())!;
        Assert.Equal(("second-wind", 1), (change["key"]!.GetValue<string>(), change["used"]!.GetValue<int>()));
        Assert.Null(delta["hitPointsCurrent"]);
        Dnd5eDeltaPatch.Detail(sheet, delta);
        Assert.True(JsonNode.DeepEquals(await GetAsync(t.S.Player, ItemTestHelpers.CharacterUrl(t.Hero)), sheet));
    }

    [Fact]
    public async Task Party_changes_patch_the_dm_party_view()
    {
        var t = await TableAsync();
        await using var dm = await JoinAsync(t, t.S.Dm);
        var party = await GetAsync(t.S.Dm, PartyUrl(t));

        await OkAsync(t.S.Dm.Client.PostAsJsonAsync($"{PartyUrl(t)}/adjust", new[] { new { characterId = t.Hero, hitPointsDelta = -3, temporaryHitPoints = 4 } }));

        var delta = (await DeltaAsync(dm)).Delta!;
        var member = party["characters"]!.AsArray().Single(m => m!["id"]!.GetValue<Guid>() == t.Hero)!.AsObject();
        Dnd5eDeltaPatch.PartyMember(member, delta);
        Assert.True(JsonNode.DeepEquals(await GetAsync(t.S.Dm, PartyUrl(t)), party));
    }

    [Fact]
    public async Task Changes_beyond_tracking_values_carry_no_delta()
    {
        var t = await TableAsync();
        await using var owner = await JoinAsync(t, t.S.Player);
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(t.Hero)}/combat";

        await OkAsync(t.S.Dm.Client.PatchAsJsonAsync(url, new { conditions = new[] { new { index = "prone" } } }));
        await OkAsync(t.S.Dm.Client.PatchAsJsonAsync(url, new { hitPointsCurrent = 12, conditions = Array.Empty<object>() }));
        await OkAsync(t.S.Dm.Client.PatchAsJsonAsync(url, new { deathSaveFailures = 1 }));

        var events = await owner.WaitForAsync(e => e.Type == CampaignEventTypes.CharacterUpdated, 3);
        Assert.All(events, e => Assert.Null(e.Delta));
    }

    [Fact]
    public async Task Replayed_events_carry_the_same_delta_for_each_recipient()
    {
        var t = await TableAsync();
        await using var owner = await JoinAsync(t, t.S.Player);
        await using var other = await JoinAsync(t, t.Other);
        var since = await owner.JoinAsync(t.S.CampaignId);

        await OkAsync(t.S.Dm.Client.PostAsJsonAsync($"{PartyUrl(t)}/adjust", new[] { new { characterId = t.Hero, hitPointsDelta = -2 } }));
        await OkAsync(t.S.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(t.Hero)}/combat", new { temporaryHitPoints = 5 }));
        var live = (await owner.WaitForAsync(e => e.Delta is not null, 2)).Concat(await other.WaitForAsync(e => e.Delta is not null, 2)).ToList();

        await using var ownerAgain = await HubEventRecorder.ConnectAsync(factory, t.S.Player);
        await using var otherAgain = await HubEventRecorder.ConnectAsync(factory, t.Other);
        await ownerAgain.JoinAsync(t.S.CampaignId, since);
        await otherAgain.JoinAsync(t.S.CampaignId, since);
        var replayed = (await ownerAgain.WaitForAsync(e => e.Delta is not null, 2)).Concat(await otherAgain.WaitForAsync(e => e.Delta is not null, 2)).ToList();

        Assert.Equal(live.Select(e => e.Seq), replayed.Select(e => e.Seq));
        Assert.All(live.Zip(replayed), p => Assert.True(JsonNode.DeepEquals(p.First.Delta, p.Second.Delta)));
        Assert.All(replayed.Skip(2), e => Assert.Equal(SharedKeys, e.Delta!.Select(p => p.Key).Order()));
        Assert.All(replayed.Take(2), e => Assert.NotNull(e.Delta!["updatedAt"]));
    }
}
