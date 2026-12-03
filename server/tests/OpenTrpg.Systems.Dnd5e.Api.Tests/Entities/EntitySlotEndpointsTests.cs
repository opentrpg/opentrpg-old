using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Entities;

public sealed class EntitySlotApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class EntitySlotEndpointsTests(EntitySlotApiFactory factory) : IClassFixture<EntitySlotApiFactory>
{
    [Fact]
    public async Task Installed_weapons_follow_slots_limits_window_and_locks_and_add_attack_lines()
    {
        var s = await ScenarioAsync();
        var hero = await MechanicAsync(s);
        var vehicle = Assert.Single((await OkAsync<CharacterDetailDto>(s.Player.Client.PostAsJsonAsync(Url(hero.Id), new { key = Vehicle }))).System().Entities!);
        Assert.True(vehicle.SlotWindowOpen);
        Assert.Equal(("longRest", 17), (vehicle.ChangeWindow, vehicle.ArmorClass));
        Assert.Equal(["An action", "2 × An action with Heavy"], Assert.Single(vehicle.Slots).ReloadLabels);
        Assert.Equal(("brazo", "Brazo de ejemplo"), (vehicle.Slots[0].Key, vehicle.Slots[0].Name));

        var bow = await AddAsync(s, hero.Id, "Longbow");
        var crossbow = await AddAsync(s, hero.Id, "Crossbow, heavy");
        var dagger = await AddAsync(s, hero.Id, "Dagger");
        var sword = await AddAsync(s, hero.Id, "Longsword");
        var maul = await AddAsync(s, hero.Id, "Maul");
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, sword, new { equipped = true })).StatusCode);

        await OkAsync<CharacterEntityDto>(InstallAsync(s.Player, hero.Id, vehicle.Id, bow));
        Assert.Equal(HttpStatusCode.Conflict, (await InstallAsync(s.Player, hero.Id, vehicle.Id, crossbow)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await InstallAsync(s.Player, hero.Id, vehicle.Id, dagger)).StatusCode);
        var armed = await OkAsync<CharacterEntityDto>(InstallAsync(s.Player, hero.Id, vehicle.Id, sword));
        Assert.Equal(["Longbow", "Longsword"], Assert.Single(armed.Slots).Items.Select(i => i.Name).Order(StringComparer.Ordinal));
        Assert.Equal(HttpStatusCode.Conflict, (await InstallAsync(s.Player, hero.Id, vehicle.Id, maul)).StatusCode);
        Assert.Contains("Brazo traducido", await SpanishErrorAsync(s.Player, HttpMethod.Post, $"{Url(hero.Id)}/{vehicle.Id}/slots/brazo/install", new { itemId = maul }));

        var inventory = await s.Player.GetInventoryAsync(hero.Id);
        Assert.False(inventory.Items.Single(i => i.Id == sword).Equipped);
        var equip = await s.Player.PatchItemAsync(hero.Id, sword, new { equipped = true });
        Assert.NotEqual(HttpStatusCode.OK, equip.StatusCode);
        Assert.Contains("Installed in Armazón de ejemplo", await equip.Content.ReadAsStringAsync(), StringComparison.Ordinal);
        var shop = await s.Dm.CreateShopAsync(s.CampaignId);
        Assert.False((await s.Player.SellAsync(shop.Id, hero.Id, sword)).IsSuccessStatusCode);
        Assert.False((await s.Player.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/stash/items/return", new { characterId = hero.Id, characterItemId = sword, quantity = 1 })).IsSuccessStatusCode);
        Assert.False((await s.Dm.Client.DeleteAsync($"{ItemTestHelpers.CharacterUrl(hero.Id)}/inventory/{sword}")).IsSuccessStatusCode);

        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsync($"{Url(hero.Id)}/{vehicle.Id}/seats/mando/enter", null)).StatusCode);
        var lines = (await s.Player.GetCharacterAsync(hero.Id)).Combat.Attacks.Where(a => a.Source == "entity").ToList();
        var swordLine = lines.Single(a => a.ItemId == sword);
        Assert.Equal((5, "1d10+3"), (swordLine.AttackBonus, swordLine.Damage));
        Assert.Contains("two-handed", swordLine.Properties);
        Assert.Contains(swordLine.AttackBreakdown!.Parts, p => p.Source == "proficiency" && p.Value == 2);
        Assert.Contains("2 × An action with Heavy", lines.Single(a => a.ItemId == bow).Notes, StringComparison.Ordinal);
        s.Player.Client.DefaultRequestHeaders.AcceptLanguage.ParseAdd("es");
        Assert.Contains("Actúa en el turno del piloto.", (await s.Player.GetCharacterAsync(hero.Id)).Combat.Entity!.Notes);
        s.Player.Client.DefaultRequestHeaders.AcceptLanguage.Clear();

        await OkAsync<CharacterEntityDto>(s.Player.Client.PutAsJsonAsync($"{Url(hero.Id)}/{vehicle.Id}/slots/brazo/items/{sword}/enhancement", new { upgradeIndex = Pneumatic }));
        swordLine = (await s.Player.GetCharacterAsync(hero.Id)).Combat.Attacks.Single(a => a.Source == "entity" && a.ItemId == sword);
        Assert.Equal("1d10+5", swordLine.Damage);
        Assert.Contains("empuje-ejemplo", swordLine.Properties);
        Assert.Contains(swordLine.DamageBreakdown!.Parts, p => p.Label == "Neumática de ejemplo (Longsword)" && p.Value == 2);

        var hit = await s.Player.Client.PostAsJsonAsync($"{Url(hero.Id)}/{vehicle.Id}/damage", new { amount = 2 });
        Assert.Equal(HttpStatusCode.OK, hit.StatusCode);
        Assert.Equal(HttpStatusCode.Conflict, (await s.Player.Client.DeleteAsync($"{Url(hero.Id)}/{vehicle.Id}/slots/brazo/items/{bow}")).StatusCode);
        var dmOut = await OkAsync<CharacterEntityDto>(s.Dm.Client.DeleteAsync($"{Url(hero.Id)}/{vehicle.Id}/slots/brazo/items/{bow}"));
        Assert.False(dmOut.SlotWindowOpen);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, bow, new { equipped = true })).StatusCode);

        await OkAsync<CharacterDetailDto>(s.Dm.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/rest/long", null));
        var rested = await OkAsync<CharacterEntityDto>(s.Player.Client.PostAsync($"{Url(hero.Id)}/{vehicle.Id}/slots/close", null));
        Assert.False(rested.SlotWindowOpen);

        await s.Dm.GiveMoneyAsync(hero.Id, 40000);
        await OkAsync<CharacterEntityDto>(s.Player.Client.PostAsync($"{Url(hero.Id)}/{vehicle.Id}/lost", null));
        var replaced = await OkAsync<CharacterEntityDto>(s.Player.Client.PostAsync($"{Url(hero.Id)}/{vehicle.Id}/replace", null));
        Assert.Empty(Assert.Single(replaced.Slots).Items);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, sword, new { equipped = true })).StatusCode);
    }

    [Fact]
    public async Task Upgrades_change_the_stat_block_add_a_use_per_rest_and_a_toggle_that_blocks_entering()
    {
        var s = await ScenarioAsync();
        var hero = await MechanicAsync(s);
        Assert.Contains(hero.Resources, r => r is { Key: Coupling, Max: 1, Recharge: "ShortRest" });
        var vehicle = Assert.Single((await OkAsync<CharacterDetailDto>(s.Player.Client.PostAsJsonAsync(Url(hero.Id), new { key = Vehicle }))).System().Entities!);
        Assert.Equal(new[] { Cabin, Legs, Coupling, Pneumatic }.Order(StringComparer.Ordinal), vehicle.Upgrades.Select(u => u.Index).Order(StringComparer.Ordinal));
        Assert.Equal(1, vehicle.Upgrades.Single(u => u.Index == Coupling).Resource!.Max);
        Assert.True(vehicle.Upgrades.Single(u => u.Index == Pneumatic).InstalledEnhancement);
        Assert.Equal(20, vehicle.Speeds["climb"]);
        Assert.Equal(60, vehicle.StatBlock!.Senses["darkvision"]);
        Assert.Equal(("Large", false), (vehicle.Size, Assert.Single(vehicle.Toggles).On));

        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsync($"{Url(hero.Id)}/{vehicle.Id}/seats/mando/enter", null)).StatusCode);
        var inside = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Equal(17, inside.Sheet.ArmorClass);
        Assert.Contains(inside.Sheet.Breakdowns["armorClass"].Parts, p => p.Label == "Cabina de ejemplo (level 3)" && p.Value == 1);
        var spanish = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(hero.Id), "es");
        Assert.Contains(spanish.GetProperty("sheet").GetProperty("breakdowns").GetProperty("armorClass").GetProperty("parts").EnumerateArray(),
            p => p.GetProperty("label").GetString() == "Cabina de ejemplo traducida (nivel 3)");
        Assert.Equal(HttpStatusCode.Conflict, (await s.Player.Client.PutAsJsonAsync($"{Url(hero.Id)}/{vehicle.Id}/toggles/plegado", new { on = true })).StatusCode);
        Assert.Contains("Plegado traducido", await SpanishErrorAsync(s.Player, HttpMethod.Put, $"{Url(hero.Id)}/{vehicle.Id}/toggles/plegado", new { on = true }));
        Assert.Equal(HttpStatusCode.OK, (await s.Player.Client.PostAsync($"{Url(hero.Id)}/exit", null)).StatusCode);

        var folded = await OkAsync<CharacterEntityDto>(s.Player.Client.PutAsJsonAsync($"{Url(hero.Id)}/{vehicle.Id}/toggles/plegado", new { on = true }));
        Assert.Equal(("Medium", true), (folded.Size, folded.Toggles.Single().On));
        Assert.Equal(HttpStatusCode.Conflict, (await s.Player.Client.PostAsync($"{Url(hero.Id)}/{vehicle.Id}/seats/mando/enter", null)).StatusCode);
        var open = await OkAsync<CharacterEntityDto>(s.Player.Client.PutAsJsonAsync($"{Url(hero.Id)}/{vehicle.Id}/toggles/plegado", new { on = false }));
        Assert.Equal("Large", open.Size);
    }

    [Fact]
    public async Task Invalid_slots_and_upgrades_are_reported_at_their_paths()
    {
        var admin = await factory.CreateAdminClientAsync();
        var vehicle = VehicleRule();
        vehicle["slots"]![0]!["allowed"]!["categories"] = new JsonArray("exotic");
        vehicle["slotLimits"]![0]!["range"] = "thrown";
        vehicle["changeWindow"] = "dawn";
        vehicle["slots"]![0]!["name"] = new string('x', 101);
        var pack = JsonNode.Parse(Pack(vehicle).ToJsonString().Replace(PackId, "talleres-malos", StringComparison.Ordinal))!.AsObject();
        var options = pack["optionSets"]![0]!["options"]!.AsArray();
        options[0]!["entityUpgrade"]!["entity"] = "nadie-ejemplo";
        options[1]!["entityUpgrade"]!["toggles"]![0]!.AsObject().Remove("key");

        var response = await admin.PostAsync(PacksUrl, new StringContent(pack.ToJsonString(), Encoding.UTF8, "application/json"));
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var body = await response.Content.ReadAsStringAsync();
        foreach (var path in new[]
        {
            "entity.slots[0].allowed.categories[0]", "entity.slots[0].name", "entity.slotLimits[0].range", "entity.changeWindow",
            "options[0].entityUpgrade.entity", "options[1].entityUpgrade.toggles[0].key",
        })
        {
            Assert.Contains(path, body, StringComparison.Ordinal);
        }
    }

    private static async Task<string> SpanishErrorAsync(SignedInUser user, HttpMethod method, string url, object body)
    {
        using var request = new HttpRequestMessage(method, url) { Content = JsonContent.Create(body) };
        request.Headers.TryAddWithoutValidation("Accept-Language", "es");
        var response = await user.Client.SendAsync(request);
        var text = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.Conflict, text);
        return text;
    }
}
