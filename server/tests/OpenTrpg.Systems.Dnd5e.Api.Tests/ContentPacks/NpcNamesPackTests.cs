using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public class NpcNamesPackTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string NamesPack = "nombres-de-prueba";

    private const string Pack = """
        {
          "formatVersion": 1, "system": "dnd5e", "id": "nombres-de-prueba", "name": "Nombres de prueba", "version": "1.0.0",
          "npcNames": [
            { "index": "nombres-de-prueba-general", "starts": ["zor", "mel"], "ends": ["ix", "ul"] },
            { "index": "nombres-de-prueba-humanos", "races": ["human"], "starts": ["bra"], "middles": ["", "do"], "ends": ["vin"], "families": ["Ventisca"] }
          ]
        }
        """;

    [Fact]
    public async Task Name_tables_import_like_any_pack_and_reach_only_the_campaigns_that_enable_them()
    {
        var admin = await factory.CreateAdminClientAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        var url = $"/api/v1/systems/dnd5e/catalog/npc-names?campaignId={s.CampaignId}";
        Assert.Empty((await s.Player.Client.GetFromJsonAsync<List<NpcNameTableDto>>(url))!);

        var imported = await admin.PostAsync(PacksUrl, new StringContent(Pack, Encoding.UTF8, "application/json"));

        Assert.Equal(HttpStatusCode.Created, imported.StatusCode);
        Assert.Contains((await s.Player.Client.GetFromJsonAsync<List<CampaignContentPackDto>>($"{s.Url}/content-packs"))!, p => p is { Id: NamesPack, IsBase: false, Enabled: false });
        Assert.Empty((await s.Player.Client.GetFromJsonAsync<List<NpcNameTableDto>>(url))!);

        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PutAsJsonAsync($"{s.Url}/content-packs", new { packIds = new[] { NamesPack } })).StatusCode);
        var tables = (await s.Player.Client.GetFromJsonAsync<List<NpcNameTableDto>>(url))!;
        Assert.Equal(2, tables.Count);
        var human = tables.Single(t => t.Races.Contains("human"));
        Assert.Equal(["bra"], human.Starts.ToArray());
        Assert.Equal(["", "do"], human.Middles.ToArray());
        Assert.Equal(["vin"], human.Ends.ToArray());
        Assert.Equal(["Ventisca"], human.Families.ToArray());
        Assert.Equal([string.Empty], tables.Single(t => t.Races.Count == 0).Middles.ToArray());

        Assert.Equal(HttpStatusCode.NoContent, (await admin.DeleteAsync($"{PacksUrl}/{NamesPack}")).StatusCode);
        Assert.Empty((await s.Player.Client.GetFromJsonAsync<List<NpcNameTableDto>>(url))!);
    }

    [Fact]
    public async Task Invalid_name_tables_are_reported_with_their_path()
    {
        var admin = await factory.CreateAdminClientAsync();
        var json = CreationPack.Build().ToJsonString().Replace(CreationPack.Id, "nombres-malos", StringComparison.Ordinal);
        var pack = JsonNode.Parse(json)!.AsObject();
        pack["npcNames"] = JsonNode.Parse("""
            [
              { "index": "nombres-malos-a", "ends": ["a"] },
              { "index": "nombres-malos-b", "starts": ["x"], "ends": [""] },
              { "index": "otro-c", "starts": ["x"], "ends": ["y"] }
            ]
            """);

        var response = await admin.PostAsync(PacksUrl, new StringContent(pack.ToJsonString(), Encoding.UTF8, "application/json"));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        var errors = document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
        foreach (var path in new[] { "npcNames[0].starts:", "npcNames[1].ends[0]:", "npcNames[2].index:" })
        {
            Assert.Contains(errors, e => e.StartsWith(path, StringComparison.Ordinal));
        }
    }
}
