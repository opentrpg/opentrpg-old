using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Entities;

public partial class EntityEndpointsTests
{
    [Fact]
    public async Task Members_list_the_free_seats_of_active_vehicles_and_outsiders_are_refused()
    {
        var e = await ScenarioAsync();
        var (player, dm) = (e.Campaign.Player, e.Campaign.Dm);
        var url = $"/api/v1/systems/dnd5e/campaigns/{e.Campaign.CampaignId}/entities/open-seats";
        Assert.Empty(await OkAsync<List<OpenSeatEntityDto>>(e.Copilot.Client.GetAsync(url)));
        var vehicle = await CreateVehicleAsync(e);

        var listed = Assert.Single(await OkAsync<List<OpenSeatEntityDto>>(e.Copilot.Client.GetAsync(url)));
        Assert.Equal((vehicle.Id, "Coloso de ejemplo", e.Hero.Id, "Piloto", "vehicle"), (listed.EntityId, listed.Name, listed.OwnerCharacterId, listed.OwnerCharacterName, listed.Kind));
        var seat = Assert.Single(listed.Seats);
        Assert.Equal(("mando", "pilot", (int?)null), (seat.Key, seat.Role, seat.FromLevel));
        Assert.Equal(["Small", "Medium"], seat.Sizes);
        Assert.Single(await OkAsync<List<OpenSeatEntityDto>>(dm.Client.GetAsync(url)));
        Assert.Single(await OkAsync<List<OpenSeatEntityDto>>(e.Campaign.Owner.Client.GetAsync(url)));
        Assert.Equal(HttpStatusCode.Forbidden, (await e.Campaign.Outsider.Client.GetAsync(url)).StatusCode);

        await OkAsync<SeatMoveResultDto>(EnterAsync(e.Copilot, e.Mate.Id, vehicle.Id, seat.Key));
        Assert.Empty(await OkAsync<List<OpenSeatEntityDto>>(player.Client.GetAsync(url)));
        await OkAsync<CharacterDetailDto>(player.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{vehicle.Id}/unseat", new { characterId = e.Mate.Id }));
        Assert.Single(await OkAsync<List<OpenSeatEntityDto>>(player.Client.GetAsync(url)));

        await OkAsync<CharacterEntityDto>(HitPointsAsync(dm, e.Hero.Id, vehicle.Id, new { kind = "set", current = 0 }));
        Assert.Empty(await OkAsync<List<OpenSeatEntityDto>>(e.Copilot.Client.GetAsync(url)));
    }

    [Fact]
    public async Task Each_viewer_gets_the_permissions_the_routes_enforce()
    {
        var e = await ScenarioAsync();
        var (player, dm) = (e.Campaign.Player, e.Campaign.Dm);
        var vehicle = await CreateVehicleAsync(e);
        Assert.Equal((true, true, true, true), Flags(vehicle.Permissions));
        Assert.Equal(("garra", "garra"), (Assert.Single(vehicle.Slots).Key, vehicle.Slots[0].Name));

        await OkAsync<CharacterEntityDto>(player.Client.PostAsync($"{Url(e.Hero.Id)}/{vehicle.Id}/slots/close", null));
        Assert.Equal((true, true, false, true), Flags((await player.GetCharacterAsync(e.Hero.Id)).System().Entities![0].Permissions));
        Assert.Equal((true, true, true, true), Flags((await dm.GetCharacterAsync(e.Hero.Id)).System().Entities![0].Permissions));

        var inside = await OkAsync<SeatMoveResultDto>(EnterAsync(e.Copilot, e.Mate.Id, vehicle.Id, "mando"));
        Assert.Equal((false, false, false, false), Flags(inside.Character.System().Occupancy!.Entity.Permissions));
        Assert.Equal((false, false, false, false), Flags((await e.Copilot.GetCharacterAsync(e.Mate.Id)).System().Occupancy!.Entity.Permissions));
    }

    [Fact]
    public async Task A_form_with_several_creatures_needs_its_index_and_one_with_a_single_creature_takes_it()
    {
        var e = await ScenarioAsync();
        var player = e.Campaign.Player;
        var grant = e.Hero.System().EntityGrants!.Single(g => g.Key == Form);
        Assert.Equal([("wolf", "Wolf"), ("panther", "Panther")], grant.Forms!.Select(f => (f.Index, f.Name)));
        Assert.Null(e.Hero.System().EntityGrants!.Single(g => g.Key == Vehicle).Forms);

        var missing = await player.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{Form}/enter", new { });
        Assert.Equal(HttpStatusCode.BadRequest, missing.StatusCode);
        Assert.Contains("Choose which form to take.", await missing.Content.ReadAsStringAsync(), StringComparison.Ordinal);
        Assert.Equal(HttpStatusCode.BadRequest, (await player.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{Form}/enter", new { formIndex = "cat" })).StatusCode);
        var panther = await OkAsync<SeatMoveResultDto>(player.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{Form}/enter", new { formIndex = "panther" }));
        Assert.Equal("Panther", panther.Character.System().Occupancy!.Entity.Name);
        await OkAsync<SeatMoveResultDto>(player.Client.PostAsync($"{Url(e.Hero.Id)}/exit", null));

        var cat = await OkAsync<SeatMoveResultDto>(player.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{CatForm}/enter", new { }));
        Assert.Equal("Cat", cat.Character.System().Occupancy!.Entity.Name);
    }

    [Fact]
    public async Task The_dm_short_rest_repairs_the_vehicle_with_the_owner_hit_dice()
    {
        var e = await ScenarioAsync();
        var (player, dm) = (e.Campaign.Player, e.Campaign.Dm);
        var vehicle = await CreateVehicleAsync(e);
        await OkAsync<EntityDamageResultDto>(dm.Client.PostAsJsonAsync($"{Url(e.Hero.Id)}/{vehicle.Id}/damage", new { amount = 20 }));
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(e.Hero.Id)}/rest/short";

        var tooMany = await dm.Client.PostAsJsonAsync(url, new { hitDice = new { fighter = 2 }, entityHitDice = new { entityId = vehicle.Id, dice = new { fighter = 2 } } });
        Assert.Equal(HttpStatusCode.BadRequest, tooMany.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await dm.Client.PostAsJsonAsync(url, new { entityHitDice = new { entityId = Guid.NewGuid(), dice = new { fighter = 1 } } })).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await player.Client.PostAsJsonAsync(url, new { entityHitDice = new { entityId = vehicle.Id, dice = new { fighter = 1 } } })).StatusCode);

        var rested = await OkAsync<CharacterDetailDto>(dm.Client.PostAsJsonAsync(url, new { hitDice = new { fighter = 1 }, entityHitDice = new { entityId = vehicle.Id, dice = new { fighter = 2 } } }));
        Assert.Equal(3, rested.System().HitDiceUsed["fighter"]);
        Assert.InRange(rested.System().Entities![0].HitPointsCurrent, 18, 30);
    }

    private static (bool, bool, bool, bool) Flags(EntityPermissionsDto p) => (p.CanRepair, p.CanSeat, p.CanInstall, p.CanToggle);
}
