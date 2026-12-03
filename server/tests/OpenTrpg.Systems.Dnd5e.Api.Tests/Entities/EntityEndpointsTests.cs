using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Entities;

public partial class EntityEndpointsTests(EntityApiFactory factory) : IClassFixture<EntityApiFactory>
{
    [Fact]
    public async Task The_owner_builds_a_vehicle_pilots_it_and_shares_its_damage()
    {
        var e = await ScenarioAsync();
        var (player, dm) = (e.Campaign.Player, e.Campaign.Dm);
        var grants = e.Hero.System().EntityGrants!;
        Assert.Equal([(CatForm, "form", false), (Form, "form", false), (Vehicle, "vehicle", false)], grants.Select(g => (g.Key, g.Kind, g.Created)));
        Assert.Null(e.Hero.System().Entities);
        Assert.Equal(HttpStatusCode.Forbidden, (await e.Copilot.Client.PostAsJsonAsync(Url(e.Hero.Id), new { key = Vehicle })).StatusCode);

        var vehicle = await CreateVehicleAsync(e);
        Assert.Equal((30, 30, 16, "active", "Large"), (vehicle.HitPointsCurrent, vehicle.HitPointsMax, vehicle.ArmorClass, vehicle.Status, vehicle.Size));
        Assert.Equal([("mando", true, 1), ("banco", false, 1)], vehicle.Seats.Select(s => (s.Key, s.Available, s.Free)));
        Assert.Equal(HttpStatusCode.Conflict, (await player.Client.PostAsJsonAsync(Url(e.Hero.Id), new { key = Vehicle })).StatusCode);

        var entered = await OkAsync<SeatMoveResultDto>(EnterAsync(player, e.Hero.Id, vehicle.Id, "mando"));
        Assert.Equal(("halfMovement", "Half your movement"), (entered.Cost, entered.CostLabel));
        var occupancy = entered.Character.System().Occupancy!;
        Assert.Equal(("mando", "pilot", true, "Not a valid target from outside."), (occupancy.SeatKey, occupancy.Role, occupancy.CoverFromOutside, occupancy.CoverText));
        Assert.Equal(HttpStatusCode.Conflict, (await EnterAsync(e.Copilot, e.Mate.Id, vehicle.Id, "banco")).StatusCode);
        Assert.Equal(HttpStatusCode.Conflict, (await EnterAsync(e.Copilot, e.Mate.Id, vehicle.Id, "mando")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await EnterAsync(e.Copilot, e.Hero.Id, vehicle.Id, "banco")).StatusCode);

        Assert.Equal(HttpStatusCode.Forbidden, (await e.Copilot.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{vehicle.Id}/damage", new { amount = 5 })).StatusCode);
        var hit = await OkAsync<EntityDamageResultDto>(dm.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{vehicle.Id}/damage", new { amount = 21 }));
        Assert.Equal((9, "active"), (hit.Outcome.HitPointsCurrent, hit.Outcome.Status));
        var share = Assert.Single(hit.Outcome.Shares);
        Assert.Equal((e.Hero.Id, 10, e.Hero.HitPointsCurrent - 10), (share.CharacterId, share.Amount, share.Outcome.HitPointsCurrent));
        Assert.Equal(e.Hero.HitPointsCurrent - 10, (await player.GetCharacterAsync(e.Hero.Id)).HitPointsCurrent);

        var mateJson = await e.Copilot.Client.GetStringAsync(ItemTestHelpers.CharacterUrl(e.Mate.Id));
        Assert.DoesNotContain("\"entities\"", mateJson);
        Assert.DoesNotContain("\"occupancy\"", mateJson);
        Assert.Equal(HttpStatusCode.Forbidden, (await e.Copilot.Client.GetAsync(ItemTestHelpers.CharacterUrl(e.Hero.Id))).StatusCode);

        var zero = await OkAsync<EntityDamageResultDto>(dm.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{vehicle.Id}/damage", new { amount = 12 }));
        Assert.Equal((0, "inactive", 6), (zero.Outcome.HitPointsCurrent, zero.Outcome.Status, zero.Outcome.Shares[0].Amount));
        Assert.Equal("mando", (await player.GetCharacterAsync(e.Hero.Id)).System().Occupancy!.SeatKey);
    }

    [Fact]
    public async Task Another_player_takes_a_free_seat_sees_the_vehicle_and_the_owner_can_unseat_them()
    {
        var e = await ScenarioAsync();
        var (player, dm) = (e.Campaign.Player, e.Campaign.Dm);
        var vehicle = await CreateVehicleAsync(e);

        var entered = await OkAsync<SeatMoveResultDto>(EnterAsync(e.Copilot, e.Mate.Id, vehicle.Id, "mando"));
        Assert.Equal((vehicle.Id, e.Hero.Id, 30), (entered.Character.System().Occupancy!.EntityId, entered.Character.System().Occupancy!.OwnerCharacterId, entered.Character.System().Occupancy!.Entity.HitPointsMax));
        Assert.Equal("Copiloto", Assert.Single((await player.GetCharacterAsync(e.Hero.Id)).System().Entities![0].Seats[0].Occupants).Name);

        await OkAsync<EntityDamageResultDto>(e.Copilot.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{vehicle.Id}/damage", new { amount = 4 }));
        var patched = await OkAsync<CharacterDetailDto>(e.Copilot.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(e.Mate.Id)}/combat", new { hitPointsCurrent = 5 }));
        Assert.Equal((5, e.Mate.HitPointsCurrent - 2), (patched.System().Occupancy!.Entity.HitPointsCurrent, patched.HitPointsCurrent));

        Assert.Equal(HttpStatusCode.Forbidden, (await HitPointsAsync(player, e.Hero.Id, vehicle.Id, new { kind = "set", current = 0 })).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await HitPointsAsync(e.Copilot, e.Hero.Id, vehicle.Id, new { kind = "repair", delta = 3 })).StatusCode);
        var set = await OkAsync<CharacterEntityDto>(HitPointsAsync(dm, e.Hero.Id, vehicle.Id, new { kind = "set", current = 0 }));
        Assert.Equal("inactive", set.Status);

        Assert.Equal(HttpStatusCode.Forbidden, (await e.Copilot.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{vehicle.Id}/unseat", new { characterId = e.Mate.Id })).StatusCode);
        var owner = await OkAsync<CharacterDetailDto>(player.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{vehicle.Id}/unseat", new { characterId = e.Mate.Id }));
        Assert.Empty(owner.System().Entities![0].Seats[0].Occupants);
        Assert.Null((await e.Copilot.GetCharacterAsync(e.Mate.Id)).System().Occupancy);
        Assert.Equal(HttpStatusCode.Conflict, (await e.Copilot.Client.PostAsync($"{Url(e.Mate.Id)}/exit", null)).StatusCode);
    }
}
