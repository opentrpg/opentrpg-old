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
    private const string Extras = "opentrpg-extras";

    [Fact]
    public async Task The_bundled_extras_pack_brings_name_tables_to_new_campaigns_and_the_dm_can_switch_it_off()
    {
        var admin = await factory.CreateAdminClientAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        var url = $"/api/v1/systems/dnd5e/catalog/npc-names?campaignId={s.CampaignId}";

        Assert.Contains((await admin.GetFromJsonAsync<List<ContentPackDto>>(PacksUrl))!, p => p is { Id: Extras, IsBase: false });
        Assert.Contains((await s.Player.Client.GetFromJsonAsync<List<CampaignContentPackDto>>($"{s.Url}/content-packs"))!, p => p is { Id: Extras, Enabled: true });
        var tables = (await s.Player.Client.GetFromJsonAsync<List<NpcNameTableDto>>(url))!;
        Assert.Equal(10, tables.Count);
        var human = tables.Single(t => t.Races.Contains("human"));
        Assert.True(human.Starts.Count > 0 && human.Ends.Count > 0 && human.Families.Count > 0);
        Assert.Contains(string.Empty, human.Middles);
        Assert.Contains(tables, t => t.Races.Count == 0);
        Assert.Equal(HttpStatusCode.Conflict, (await admin.DeleteAsync($"{PacksUrl}/{Extras}")).StatusCode);

        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PutAsJsonAsync($"{s.Url}/content-packs", new { packIds = Array.Empty<string>() })).StatusCode);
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
