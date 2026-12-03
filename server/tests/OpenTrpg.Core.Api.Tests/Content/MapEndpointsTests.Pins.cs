using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Maps;

namespace OpenTrpg.Core.Api.Tests.Content;

public sealed partial class MapEndpointsTests
{
    [Fact]
    public async Task Pins_are_validated_moved_edited_and_deleted()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        var pinsUrl = $"/api/v1/maps/{map.Id}/pins";

        foreach (var body in new object[]
                 {
                     new { x = 1.5, y = 0.5, title = "x", icon = "place", visibility = "Players" },
                     new { x = 0.5, y = -0.1, title = "x", icon = "place", visibility = "Players" },
                     new { y = 0.5, title = "x", icon = "place", visibility = "Players" },
                     new { x = 0.5, y = 0.5, title = new string('t', 101), icon = "place", visibility = "Players" },
                     new { x = 0.5, y = 0.5, title = "x", icon = "castle", visibility = "Players" },
                     new { x = 0.5, y = 0.5, title = "x", icon = "place", color = "red", visibility = "Players" },
                     new { x = 0.5, y = 0.5, title = "x", icon = "place", visibility = "Nobody" },
                     new { x = 0.5, y = 0.5, title = "x", icon = "place", visibility = "Players", loreEntryId = Guid.NewGuid() },
                 })
        {
            Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PostAsJsonAsync(pinsUrl, body)).StatusCode);
        }

        var edges = await scenario.Dm.Client.PostAsJsonAsync(pinsUrl, new { x = 0, y = 1, title = "Borde", icon = "custom", visibility = "DmOnly" });
        Assert.Equal(HttpStatusCode.Created, edges.StatusCode);
        var pin = await scenario.Dm.CreatePinAsync(map.Id, "Ciudad");
        Assert.Equal("#FF8800", pin.Color);
        Assert.Equal("Nota", pin.Note);

        var moved = await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{pin.Id}", new { x = 0.9, y = 0.1, title = "Capital", icon = "city", color = (string?)null, note = "", visibility = "DmOnly" });
        Assert.Equal(HttpStatusCode.OK, moved.StatusCode);
        var updated = (await moved.Content.ReadFromJsonAsync<MapPinDto>())!;
        Assert.Equal((0.9, 0.1), (updated.X, updated.Y));
        Assert.Equal("Capital", updated.Title);
        Assert.Equal("city", updated.Icon);
        Assert.Null(updated.Color);
        Assert.Null(updated.Note);
        Assert.Equal("DmOnly", updated.Visibility);

        var untitled = await scenario.Dm.Client.PostAsJsonAsync(pinsUrl, new { x = 0.3, y = 0.3, title = "  ", icon = "place", visibility = "Players" });
        Assert.Equal(HttpStatusCode.Created, untitled.StatusCode);
        var untitledPin = (await untitled.Content.ReadFromJsonAsync<MapPinDto>())!;
        Assert.Equal(string.Empty, untitledPin.Title);
        Assert.Equal(HttpStatusCode.NoContent, (await scenario.Dm.Client.DeleteAsync($"{pinsUrl}/{untitledPin.Id}")).StatusCode);
        var renamed = await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{pin.Id}", new { title = "" });
        Assert.Equal(string.Empty, (await renamed.Content.ReadFromJsonAsync<MapPinDto>())!.Title);

        var untouched = await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{pin.Id}", new { title = "Solo título" });
        Assert.Equal(0.9, (await untouched.Content.ReadFromJsonAsync<MapPinDto>())!.X);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{pin.Id}", new { x = 2 })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{Guid.NewGuid()}", new { x = 0.1 })).StatusCode);

        Assert.Equal(HttpStatusCode.NoContent, (await scenario.Dm.Client.DeleteAsync($"{pinsUrl}/{pin.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await scenario.Dm.Client.DeleteAsync($"{pinsUrl}/{pin.Id}")).StatusCode);
        var remaining = await scenario.Dm.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{map.Id}");
        Assert.Equal(["Borde"], remaining!.Pins.Select(p => p.Title));
    }

    [Fact]
    public async Task Pin_label_offset_is_optional_validated_and_survives_unrelated_edits()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        var pinsUrl = $"/api/v1/maps/{map.Id}/pins";

        var plain = await scenario.Dm.CreatePinAsync(map.Id, "Sin etiqueta movida");
        Assert.Null(plain.LabelOffsetX);
        Assert.Null(plain.LabelOffsetY);

        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PostAsJsonAsync(
            pinsUrl, new { x = 0.5, y = 0.5, title = "x", icon = "place", visibility = "Players", labelOffsetX = 1.5 })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{plain.Id}", new { labelOffsetY = -2 })).StatusCode);

        var created = await scenario.Dm.Client.PostAsJsonAsync(
            pinsUrl, new { x = 0.5, y = 0.5, title = "Fortaleza", icon = "city", visibility = "Players", labelOffsetX = 0.03, labelOffsetY = -0.02 });
        Assert.Equal(HttpStatusCode.Created, created.StatusCode);
        var pin = (await created.Content.ReadFromJsonAsync<MapPinDto>())!;
        Assert.Equal((0.03, -0.02), (pin.LabelOffsetX, pin.LabelOffsetY));

        var dragged = await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{pin.Id}", new { labelOffsetX = -0.1, labelOffsetY = 0.05 });
        Assert.Equal(HttpStatusCode.OK, dragged.StatusCode);
        var reloaded = (await scenario.Dm.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{map.Id}"))!.Pins.Single(p => p.Id == pin.Id);
        Assert.Equal((-0.1, 0.05), (reloaded.LabelOffsetX, reloaded.LabelOffsetY));

        var moved = await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{pin.Id}", new { x = 0.2, title = "Fortaleza vieja" });
        var afterMove = (await moved.Content.ReadFromJsonAsync<MapPinDto>())!;
        Assert.Equal((-0.1, 0.05), (afterMove.LabelOffsetX, afterMove.LabelOffsetY));
    }

    [Fact]
    public async Task Pins_lead_to_other_maps_of_the_campaign_and_hidden_targets_stay_hidden_from_players()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var foreign = await factory.CreateCampaignScenarioAsync();
        var island = await scenario.Dm.CreateMapAsync(scenario.CampaignId, "Isla");
        var city = await scenario.Dm.CreateMapAsync(scenario.CampaignId, "Ciudad");
        var dungeon = await scenario.Dm.CreateMapAsync(scenario.CampaignId, "Mazmorra", "DmOnly");
        var foreignMap = await foreign.Dm.CreateMapAsync(foreign.CampaignId);
        var pinsUrl = $"/api/v1/maps/{island.Id}/pins";
        var body = (Guid target) => new { x = 0.5, y = 0.5, title = "Puerta", icon = "city", visibility = "Players", linkedMapId = target };

        var created = await scenario.Dm.Client.PostAsJsonAsync(pinsUrl, body(city.Id));
        Assert.Equal(HttpStatusCode.Created, created.StatusCode);
        var pin = (await created.Content.ReadFromJsonAsync<MapPinDto>())!;
        Assert.Equal(city.Id, pin.LinkedMapId);

        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PostAsJsonAsync(pinsUrl, body(foreignMap.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PostAsJsonAsync(pinsUrl, body(island.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{pin.Id}", new { linkedMapId = Guid.NewGuid() })).StatusCode);

        var moved = await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{pin.Id}", new { x = 0.2 });
        Assert.Equal(city.Id, (await moved.Content.ReadFromJsonAsync<MapPinDto>())!.LinkedMapId);

        await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{pin.Id}", new { linkedMapId = dungeon.Id });
        var playerView = await scenario.Player.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{island.Id}");
        var dmView = await scenario.Dm.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{island.Id}");
        Assert.Null(playerView!.Pins.Single().LinkedMapId);
        Assert.Equal(dungeon.Id, dmView!.Pins.Single().LinkedMapId);

        Assert.Equal(HttpStatusCode.NoContent, (await scenario.Dm.Client.DeleteAsync($"/api/v1/maps/{dungeon.Id}")).StatusCode);
        var afterDelete = await scenario.Dm.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{island.Id}");
        Assert.Null(afterDelete!.Pins.Single().LinkedMapId);

        await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{pin.Id}", new { linkedMapId = city.Id });
        var unlinked = await scenario.Dm.Client.PatchAsJsonAsync($"{pinsUrl}/{pin.Id}", new { linkedMapId = (Guid?)null });
        Assert.Null((await unlinked.Content.ReadFromJsonAsync<MapPinDto>())!.LinkedMapId);
    }

    [Fact]
    public async Task Pins_link_to_lore_entries_of_the_campaign_and_are_unlinked_when_the_entry_is_deleted()
    {
        var scenario = await factory.CreateCampaignScenarioAsync();
        var foreign = await factory.CreateCampaignScenarioAsync();
        var map = await scenario.Dm.CreateMapAsync(scenario.CampaignId);
        var lore = await scenario.Dm.CreateLoreAsync(scenario.CampaignId, "Ciudad");
        var foreignLore = await foreign.Dm.CreateLoreAsync(foreign.CampaignId, "Ajena");

        var pin = await scenario.Dm.CreatePinAsync(map.Id, loreEntryId: lore.Id);
        Assert.Equal(lore.Id, pin.LoreEntryId);
        Assert.Equal(HttpStatusCode.BadRequest, (await scenario.Dm.Client.PatchAsJsonAsync($"/api/v1/maps/{map.Id}/pins/{pin.Id}", new { loreEntryId = foreignLore.Id })).StatusCode);

        await scenario.Dm.Client.DeleteAsync($"/api/v1/lore/{lore.Id}");

        var reloaded = await scenario.Dm.Client.GetFromJsonAsync<MapDto>($"/api/v1/maps/{map.Id}");
        Assert.Null(reloaded!.Pins.Single().LoreEntryId);
    }
}
