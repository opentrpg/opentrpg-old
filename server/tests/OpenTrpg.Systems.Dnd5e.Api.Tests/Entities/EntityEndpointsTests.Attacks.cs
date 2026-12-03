using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Entities;

public partial class EntityEndpointsTests
{
    [Fact]
    public async Task The_vehicle_attacks_as_many_times_per_action_as_its_pilot()
    {
        var e = await ScenarioAsync();
        var vehicle = await CreateVehicleAsync(e);
        var patch = await e.Campaign.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(e.Hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", subclassIndex = Subclass, level = 5 } },
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());

        var inside = (await OkAsync<SeatMoveResultDto>(EnterAsync(e.Campaign.Player, e.Hero.Id, vehicle.Id, "mando"))).Character.System();

        Assert.Equal(2, inside.Sheet.AttacksPerAction);
        Assert.Equal((2, "2 attacks per Attack action"), (inside.Combat.Entity!.AttacksPerAction, inside.Combat.Entity.AttacksLabel));
    }
}
