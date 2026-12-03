using System.Net;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PanelPackTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    [Fact]
    public async Task Invalid_panel_rows_and_effects_are_reported_with_their_path()
    {
        var admin = await factory.CreateAdminClientAsync();
        var panel = JsonNode.Parse("""
            [
              { "id": "bad", "kind": "widget" },
              { "id": "a", "kind": "counter" },
              { "id": "b", "kind": "note", "text": "x", "resource": "r" },
              { "id": "c", "kind": "die", "byLevel": { "1": "d6" }, "resource": "x" },
              { "id": "d", "kind": "action", "label": "D", "effects": [{ "kind": "heal", "expr": "1d7+prof", "target": "self" }] },
              { "id": "d", "kind": "note", "text": "dup" },
              { "id": "f", "kind": "action", "label": "F", "effects": [{ "kind": "teleport" }] },
              { "id": "g", "kind": "list", "source": "spellbook", "minLevel": 25 },
              { "id": "h", "kind": "list", "source": "beasts", "values": { "max-cr": "1", "fly": "0" } },
              { "id": "i", "kind": "note", "text": "x", "minLevel": 5, "maxLevel": 3 },
              { "id": "j", "kind": "die", "byLevel": { "1": "2d6", "3": "21d6" } },
              { "id": "k", "kind": "note", "text": "x", "values": { "v": "1" } },
              { "id": "l", "kind": "note", "text": "x", "values": { "v": "1" }, "labels": { "v": "V", "w": "W" }, "localized": { "1x": { "labels": { "v": "V" } }, "es": { "labels": { "z": "Z" } } } },
              { "id": "m", "kind": "action", "label": "M", "effects": [{ "kind": "state", "key": "s", "modifiers": [{ "kind": "speed", "value": "1" }, { "kind": "damageBonus" }] }] },
              { "id": "n", "kind": "action", "label": "N", "effects": [{ "kind": "concentrate", "spell": "s", "dice": "1d7" }] },
              { "id": "o", "kind": "note", "text": "x", "values": { "v": "characterLevel+1" }, "labels": { "v": "V" } },
              { "id": "p", "kind": "action", "label": "P", "effects": [{ "kind": "state", "key": "p", "modifiers": [
                { "kind": "damageBonus", "value": "1", "condition": "meleeStrength" },
                { "kind": "attackBonus", "value": "1", "condition": { "cantrip": true } },
                { "kind": "attackBonus", "value": "1", "condition": { "all": [{ "attackRange": "Melee" }, { "state": "nadie-declara" }] } }] }] },
              { "id": "q", "kind": "state", "key": "q" },
              { "id": "r", "kind": "target", "label": "R", "key": "r", "dice": "1d6" },
              { "id": "s", "kind": "boxes", "label": "S" },
              { "id": "t", "kind": "hitPointCast", "resource": "x" },
              { "id": "u", "kind": "state", "label": "U", "key": "u", "endsOn": "dawn" }
            ]
            """);
        var pack = CreationPack.Build();
        pack["id"] = "panel-malo";
        var json = pack.ToJsonString().Replace(CreationPack.Id, "panel-malo", StringComparison.Ordinal);
        pack = JsonNode.Parse(json)!.AsObject();
        pack["classes"]![0]!["panel"] = panel;

        var response = await admin.PostAsync(PacksUrl, new StringContent(pack.ToJsonString(), Encoding.UTF8, "application/json"));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        var errors = document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
        foreach (var path in new[]
                 {
                     "classes[0].panel[0].kind:",
                     "classes[0].panel[1].resource:",
                     "classes[0].panel[2].resource:",
                     "classes[0].panel[3]:",
                     "classes[0].panel[4].effects[0].expr:",
                     "classes[0].panel[5].id:",
                     "classes[0].panel[6].effects[0].kind:",
                     "classes[0].panel[7].minLevel:",
                     "classes[0].panel[8].values.swim:",
                     "classes[0].panel[9].maxLevel:",
                     "classes[0].panel[10].byLevel.3:",
                     "classes[0].panel[11].labels.v:",
                     "classes[0].panel[12].labels.w:",
                     "classes[0].panel[12].localized.1x:",
                     "classes[0].panel[12].localized.es.labels.z:",
                     "classes[0].panel[13].effects[0].modifiers[0].kind:",
                     "classes[0].panel[13].effects[0].modifiers[1].value:",
                     "classes[0].panel[14].effects[0].dice:",
                     "classes[0].panel[15].values.v: Unknown name 'characterLevel'",
                     "classes[0].panel[16].effects[0].modifiers[0].condition: A condition is an object",
                     "classes[0].panel[16].effects[0].modifiers[1].condition: Condition not allowed",
                     "classes[0].panel[16].effects[0].modifiers[2].condition: The state 'nadie-declara'",
                     "classes[0].panel[17].label:",
                     "classes[0].panel[18].dice:",
                     "classes[0].panel[19].resource:",
                     "classes[0].panel[20].resource:",
                     "classes[0].panel[21].endsOn:",
                 })
        {
            Assert.Contains(errors, e => e.StartsWith(path, StringComparison.Ordinal));
        }
    }

    [Fact]
    public async Task A_die_row_needs_a_resource_with_dice_and_a_uses_row_a_resource_that_exists()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = CreationPack.Renamed(CreationPack.Build(), "panel-recursos");
        pack["classes"]![0]!["panel"] = JsonNode.Parse("""
            [
              { "id": "a", "kind": "die", "feature": "x", "resource": "panel-recursos-plegarias" },
              { "id": "b", "kind": "counter", "feature": "x", "resource": "panel-recursos-ninguno" },
              { "id": "c", "kind": "boxes", "feature": "x", "resource": "panel-recursos-ninguno" },
              { "id": "d", "kind": "counter", "feature": "x", "resource": "panel-recursos-plegarias" }
            ]
            """);

        var response = await admin.PostAsync(PacksUrl, new StringContent(pack.ToJsonString(), Encoding.UTF8, "application/json"));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        var errors = document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).Where(e => e.StartsWith("classes[0].panel", StringComparison.Ordinal)).ToList();
        Assert.Equal(3, errors.Count);
        Assert.StartsWith("classes[0].panel[0].resource: A die row needs a resource with dice: 'panel-recursos-plegarias'", errors[0], StringComparison.Ordinal);
        Assert.StartsWith("classes[0].panel[1].resource: The resource 'panel-recursos-ninguno' does not exist", errors[1], StringComparison.Ordinal);
        Assert.StartsWith("classes[0].panel[2].resource: The resource 'panel-recursos-ninguno' does not exist", errors[2], StringComparison.Ordinal);
    }
}
