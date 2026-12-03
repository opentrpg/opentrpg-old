using System.Net;
using System.Net.Http.Json;
using System.Text;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;
using OpenTrpg.Systems.Dnd5e.Application.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Entities;

public partial class EntityEndpointsTests
{
    [Fact]
    public async Task The_pilot_sheet_merges_the_vehicle_and_attacks_with_a_chosen_ability()
    {
        var e = await ScenarioAsync();
        var player = e.Campaign.Player;
        var vehicle = await CreateVehicleAsync(e);
        var before = (await player.GetCharacterAsync(e.Hero.Id)).System();

        var inside = (await OkAsync<SeatMoveResultDto>(EnterAsync(player, e.Hero.Id, vehicle.Id, "mando"))).Character.System();

        var sheet = inside.Sheet;
        Assert.Equal((16, "Large", 35, 17), (sheet.ArmorClass, sheet.Size, sheet.Speed, sheet.Abilities["str"].Score));
        Assert.Equal("Coloso de ejemplo (inside)", Assert.Single(sheet.Breakdowns["armorClass"].Parts).Label);
        Assert.Equal(("Coloso de ejemplo (inside)", 1), (sheet.Breakdowns["save.str"].Parts[^1].Label, sheet.Breakdowns["save.str"].Parts[^1].Value));
        Assert.Equal(before.Sheet.Initiative + 2, sheet.Initiative);
        Assert.Contains(sheet.Immunities!, i => i.Type == "psychic");
        var combat = inside.Combat;
        Assert.Equal(2, combat.Attacks.Count);
        Assert.All(combat.Attacks, a => Assert.Equal(("entity", 5, "2d6+3"), (a.Source, a.AttackBonus, a.Damage)));
        Assert.Equal((1, "int"), (combat.Entity!.AttacksPerAction, combat.Entity.AttackAbility));
        Assert.Equal(["attack", "dash", "disengage", "hide", "useObject"], combat.Entity.ConvertedActions.Select(a => a.Key));
        Assert.Equal("int", inside.Occupancy!.AttackAbility);

        var url = $"{Url(e.Hero.Id)}/attack-ability";
        Assert.Equal(HttpStatusCode.Forbidden, (await e.Copilot.Client.PutAsJsonAsync(url, new { ability = "str" })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await player.Client.PutAsJsonAsync(url, new { ability = "cha" })).StatusCode);
        var chosen = (await OkAsync<CharacterDetailDto>(player.Client.PutAsJsonAsync(url, new { ability = "str" }))).System();
        Assert.All(chosen.Combat.Attacks, a => Assert.Equal((4, "2d6+2"), (a.AttackBonus, a.Damage)));

        var outside = (await OkAsync<SeatMoveResultDto>(player.Client.PostAsync($"{Url(e.Hero.Id)}/exit", null))).Character.System();
        Assert.Equal((before.Sheet.ArmorClass, before.Sheet.Initiative), (outside.Sheet.ArmorClass, outside.Sheet.Initiative));
        Assert.Null(outside.Combat.Entity);
    }

    [Fact]
    public async Task The_owner_orders_an_empty_vehicle_within_the_pack_limits()
    {
        var e = await ScenarioAsync();
        var vehicle = await CreateVehicleAsync(e);
        var url = $"{Url(e.Hero.Id)}/{vehicle.Id}/order";

        Assert.Equal(HttpStatusCode.Forbidden, (await e.Copilot.Client.PutAsJsonAsync(url, new { order = "wait" })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await e.Campaign.Player.Client.PutAsJsonAsync(url, new { order = "follow", distance = 40 })).StatusCode);
        var order = (await OkAsync<CharacterEntityDto>(e.Campaign.Player.Client.PutAsJsonAsync(url, new { order = "follow", distance = 20 }))).Order!;
        Assert.Equal(("follow", (int?)20, true, (int?)30), (order.Current, order.Distance, order.Active, order.FollowMaxDistance));
        Assert.Equal("Without a pilot it follows its owner within 20 ft.", order.CurrentText);

        await OkAsync<SeatMoveResultDto>(EnterAsync(e.Copilot, e.Mate.Id, vehicle.Id, "mando"));
        Assert.False((await e.Campaign.Player.GetCharacterAsync(e.Hero.Id)).System().Entities![0].Order!.Active);
    }

    [Fact]
    public async Task The_encounter_shows_the_vehicle_of_a_pilot_and_the_dm_damages_it_through_the_combatant()
    {
        var e = await ScenarioAsync();
        var (player, dm) = (e.Campaign.Player, e.Campaign.Dm);
        var vehicle = await CreateVehicleAsync(e);
        await OkAsync<SeatMoveResultDto>(EnterAsync(player, e.Hero.Id, vehicle.Id, "mando"));
        var encounterUrl = $"/api/v1/systems/dnd5e/campaigns/{e.Campaign.CampaignId}/encounter";
        var added = await OkAsync<EncounterDto>(dm.Client.PostAsJsonAsync($"{encounterUrl}/combatants", new { characterId = e.Hero.Id }));
        var combatant = Assert.Single(added.Combatants);
        Assert.Equal((vehicle.Id, 16, 30, true, "pilot"), (combatant.Entity!.Id, combatant.Entity.ArmorClass, combatant.Entity.HitPointsCurrent, combatant.Entity.Cover, combatant.Entity.Role));
        Assert.Equal((0, "Not a valid target from outside."), (combatant.Entity.HitPointsTemp, combatant.Entity.CoverText));
        var temporary = await dm.Client.PostAsJsonAsync($"{encounterUrl}/hit-points", new[] { new { combatantId = combatant.Id, grantTemporaryHitPoints = 5, entityId = vehicle.Id } });
        Assert.Equal(HttpStatusCode.BadRequest, temporary.StatusCode);
        Assert.Contains("Temporary hit points go to the character", await temporary.Content.ReadAsStringAsync(), StringComparison.Ordinal);
        var undone = await OkAsync<EncounterDto>(dm.Client.PostAsJsonAsync($"{encounterUrl}/hit-points", new[] { new { combatantId = combatant.Id, setTemporaryHitPoints = 4, entityId = vehicle.Id } }));
        Assert.Equal(4, undone.Combatants[0].Entity!.HitPointsTemp);
        await OkAsync<EncounterDto>(dm.Client.PostAsJsonAsync($"{encounterUrl}/hit-points", new[] { new { combatantId = combatant.Id, setTemporaryHitPoints = 0, entityId = vehicle.Id } }));

        var hit = await OkAsync<EncounterDto>(dm.Client.PostAsJsonAsync($"{encounterUrl}/hit-points", new[] { new { combatantId = combatant.Id, hitPointsDelta = -10, entityId = vehicle.Id } }));
        var outcome = Assert.Single(hit.EntityDamage!);
        Assert.Equal((20, 5), (outcome.HitPointsCurrent, Assert.Single(outcome.Shares).Amount));
        Assert.Equal(20, hit.Combatants[0].Entity!.HitPointsCurrent);
        Assert.Equal(e.Hero.HitPointsCurrent - 5, hit.Combatants[0].HitPointsCurrent);

        var set = await OkAsync<EncounterDto>(dm.Client.PostAsJsonAsync($"{encounterUrl}/hit-points", new[] { new { combatantId = combatant.Id, setHitPointsCurrent = 12 } }));
        Assert.Equal((12, e.Hero.HitPointsCurrent - 5), (set.Combatants[0].Entity!.HitPointsCurrent, set.Combatants[0].HitPointsCurrent));
        var healed = await OkAsync<EncounterDto>(dm.Client.PostAsJsonAsync($"{encounterUrl}/hit-points", new[] { new { combatantId = combatant.Id, hitPointsDelta = 3 } }));
        Assert.Equal(15, healed.Combatants[0].Entity!.HitPointsCurrent);
        Assert.Null(healed.EntityDamage);
        Assert.Equal(HttpStatusCode.BadRequest, (await dm.Client.PostAsJsonAsync($"{encounterUrl}/hit-points", new[] { new { combatantId = combatant.Id, hitPointsDelta = -1, entityId = Guid.NewGuid() } })).StatusCode);
    }

    [Fact]
    public async Task A_pack_entity_reports_its_errors_at_exact_paths()
    {
        var vehicle = VehicleRule();
        vehicle["statBlock"]!["armorClass"] = "13+pilot:mod:int";
        vehicle["seats"]![0]!["role"] = "driver";
        vehicle["seats"]![0]!["whileInside"]!["merge"]!["armorClass"] = "both";
        vehicle["sharedDamage"]![0]!["fraction"] = "3/2";
        vehicle["control"]!["convertedActions"]![0] = "fly";
        vehicle["withoutPilot"]!["orders"]![0] = "guard";
        vehicle["replacement"]!["cost"]!["currency"] = "zz";
        var form = FormRule();
        form["seats"] = VehicleRule()["seats"]!.DeepClone();
        var json = EntityPack(vehicle, form).ToJsonString().Replace(PackId, "vehiculos-malos", StringComparison.Ordinal);

        var admin = await factory.CreateAdminClientAsync();
        var response = await admin.PostAsync(PacksUrl, new StringContent(json, Encoding.UTF8, "application/json"));
        var body = await response.Content.ReadAsStringAsync();

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        const string feature = "classes[0].subclasses[0].levels[0].features";
        foreach (var path in new[]
                 {
                     $"{feature}[0].entity.statBlock.armorClass", $"{feature}[0].entity.seats[0].role", $"{feature}[0].entity.seats[0].whileInside.merge.armorClass",
                     $"{feature}[0].entity.sharedDamage[0].fraction", $"{feature}[0].entity.control.convertedActions[0]", $"{feature}[0].entity.withoutPilot.orders[0]",
                     $"{feature}[0].entity.replacement.cost.currency", $"{feature}[1].entity.seats",
                 })
        {
            Assert.Contains(path + ":", body, StringComparison.Ordinal);
        }
    }
}
