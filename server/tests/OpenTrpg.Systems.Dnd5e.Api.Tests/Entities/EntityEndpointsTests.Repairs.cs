using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Entities;

public partial class EntityEndpointsTests
{
    [Fact]
    public async Task The_owner_repairs_without_the_dm_and_pays_a_replacement()
    {
        var e = await ScenarioAsync();
        var (player, dm) = (e.Campaign.Player, e.Campaign.Dm);
        var vehicle = await CreateVehicleAsync(e);
        var url = $"{Url(e.Hero.Id)}/{vehicle.Id}";
        await OkAsync<CharacterEntityDto>(HitPointsAsync(dm, e.Hero.Id, vehicle.Id, new { kind = "set", current = 0 }));

        var quick = await OkAsync<CharacterEntityDto>(player.Client.PostAsync($"{url}/repair/quick", null));
        Assert.Equal((true, 15), (quick.QuickRepair, quick.Speeds["walk"]));
        var hurt = await OkAsync<EntityDamageResultDto>(dm.Client.PostAsJsonAsync($"{url}/damage", new { amount = 1 }));
        Assert.Equal((false, 0), (hurt.Entity.QuickRepair, hurt.Entity.Speeds["walk"]));

        Assert.Equal(HttpStatusCode.Conflict, (await HitPointsAsync(player, e.Hero.Id, vehicle.Id, new { kind = "heal", delta = 5 })).StatusCode);
        Assert.Equal(2, (await OkAsync<CharacterEntityDto>(HitPointsAsync(player, e.Hero.Id, vehicle.Id, new { kind = "heal", delta = 2, affects = new[] { "construct" } }))).HitPointsCurrent);
        Assert.Equal((5, "active"), await StateAsync(HitPointsAsync(player, e.Hero.Id, vehicle.Id, new { kind = "repair", delta = 3 })));

        var tooMany = await player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(e.Hero.Id)}/rest-requests", new { kind = "short", hitDice = new { fighter = 2 }, entityHitDice = new { entityId = vehicle.Id, dice = new { fighter = 2 } } });
        Assert.Equal(HttpStatusCode.BadRequest, tooMany.StatusCode);
        var rest = await player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(e.Hero.Id)}/rest-requests", new { kind = "short", entityHitDice = new { entityId = vehicle.Id, dice = new { fighter = 2 } } });
        Assert.True(rest.IsSuccessStatusCode, await rest.Content.ReadAsStringAsync());
        var restId = (await rest.Content.ReadFromJsonAsync<JsonObject>())!["id"]!.GetValue<Guid>();
        Assert.True((await dm.Client.PostAsync($"/api/v1/rest-requests/{restId}/approve", null)).IsSuccessStatusCode);
        var rested = await player.GetCharacterAsync(e.Hero.Id);
        Assert.Equal(2, rested.System().HitDiceUsed["fighter"]);
        Assert.InRange(rested.System().Entities![0].HitPointsCurrent, 13, 30);

        await OkAsync<CharacterDetailDto>(dm.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(e.Hero.Id)}/rest/long", null));
        Assert.Equal(30, (await player.GetCharacterAsync(e.Hero.Id)).System().Entities![0].HitPointsCurrent);

        Assert.Equal("lost", (await OkAsync<CharacterEntityDto>(player.Client.PostAsync($"{url}/lost", null))).Status);
        Assert.Equal(HttpStatusCode.Conflict, (await EnterAsync(player, e.Hero.Id, vehicle.Id, "mando")).StatusCode);
        Assert.Equal(HttpStatusCode.Conflict, (await player.Client.PostAsync($"{url}/replace", null)).StatusCode);
        await dm.GiveMoneyAsync(e.Hero.Id, 40000);
        Assert.Equal((30, "active"), await StateAsync(player.Client.PostAsync($"{url}/replace", null)));
        Assert.Equal(0, (await player.GetCharacterAsync(e.Hero.Id)).Money);
        Assert.Contains("Coloso de ejemplo", await dm.Client.GetStringAsync($"{e.Campaign.Url}/transactions"));
    }

    [Fact]
    public async Task Entity_errors_name_the_entity_in_the_request_language()
    {
        var e = await ScenarioAsync();
        var player = e.Campaign.Player;
        var vehicle = await CreateVehicleAsync(e);
        var url = $"{Url(e.Hero.Id)}/{vehicle.Id}";
        Assert.Equal("lost", (await OkAsync<CharacterEntityDto>(player.Client.PostAsync($"{url}/lost", null))).Status);

        Assert.Contains("Coloso traducido", await ConflictAsync(player, $"{url}/seats/mando/enter", "es"));
        Assert.Contains("Coloso de ejemplo", await ConflictAsync(player, $"{url}/seats/mando/enter", null));
    }

    private static async Task<string> ConflictAsync(SignedInUser user, string url, string? language)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, url);
        if (language is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", language);
        }

        var response = await user.Client.SendAsync(request);
        var text = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.Conflict, text);
        return text;
    }

    [Fact]
    public async Task A_form_takes_damage_first_reverts_at_zero_and_takes_combat_hit_points()
    {
        var e = await ScenarioAsync();
        var player = e.Campaign.Player;
        Assert.Equal(HttpStatusCode.BadRequest, (await player.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{Form}/enter", new { formIndex = "brown-bear" })).StatusCode);
        var entered = await OkAsync<SeatMoveResultDto>(player.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{Form}/enter", new { formIndex = "wolf" }));
        var occupancy = entered.Character.System().Occupancy!;
        Assert.Equal(("self", "form", 11, "Wolf"), (occupancy.SeatKey, occupancy.Entity.Kind, occupancy.Entity.HitPointsMax, occupancy.Entity.Name));
        Assert.Equal(HttpStatusCode.Conflict, (await player.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{Form}/enter", new { formIndex = "wolf" })).StatusCode);

        var hit = await OkAsync<DamageResultDto>(player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(e.Hero.Id)}/damage", new { amount = 15 }));
        Assert.Equal((true, 4), (hit.Outcome.Form!.Reverted, hit.Outcome.Form.Overflow));
        Assert.Equal(e.Hero.HitPointsCurrent - 4, hit.Character.HitPointsCurrent);
        Assert.Null(hit.Character.System().Occupancy);
        Assert.Null(hit.Character.System().Entities);

        var again = await OkAsync<SeatMoveResultDto>(player.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{Form}/enter", new { formIndex = "wolf" }));
        var formId = again.Character.System().Occupancy!.EntityId;
        var patched = await OkAsync<CharacterDetailDto>(player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(e.Hero.Id)}/combat", new { hitPointsCurrent = 3 }));
        Assert.Equal((3, e.Hero.HitPointsCurrent - 4), (patched.System().Occupancy!.Entity.HitPointsCurrent, patched.HitPointsCurrent));
        Assert.Equal(11, (await OkAsync<CharacterEntityDto>(HitPointsAsync(player, e.Hero.Id, formId, new { kind = "heal", delta = 20 }))).HitPointsCurrent);

        var exit = await OkAsync<SeatMoveResultDto>(player.Client.PostAsync($"{Url(e.Hero.Id)}/exit", null));
        Assert.Null(exit.Character.System().Occupancy);
        Assert.Null(exit.Character.System().Entities);
    }

    private static async Task<(int, string)> StateAsync(Task<HttpResponseMessage> call)
    {
        var entity = await OkAsync<CharacterEntityDto>(call);
        return (entity.HitPointsCurrent, entity.Status);
    }
}
