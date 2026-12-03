using System.Net;
using System.Net.Http.Json;
using System.Text;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PanelPackTests
{
    private const string Storm = "panel-datos-tormenta";

    private const string DataPack = """
        {
          "formatVersion": 1, "system": "dnd5e", "id": "panel-datos", "name": "Panel de datos", "version": "1",
          "classes": [{ "extends": "sorcerer", "subclasses": [{
            "index": "panel-datos-tormenta", "name": "Tormenta de ejemplo",
            "panel": [
              { "id": "metamagic", "kind": "list", "source": "classFeatures", "filter": "metamagic",
                "values": { "extra": "prof" }, "labels": { "extra": "Extra points" }, "localized": { "es": { "labels": { "extra": "Puntos extra" } } } },
              { "id": "oleada", "kind": "list", "source": "rollTables" }
            ] }] }],
          "rollTables": [{ "key": "panel-datos-oleada", "name": "Oleada de ejemplo", "dice": "d20", "subclassIndex": "panel-datos-tormenta",
            "entries": [{ "from": 1, "to": 20, "text": "Efecto." }] }]
        }
        """;

    [Fact]
    public async Task A_subclass_row_merges_into_the_class_row_and_lists_its_roll_tables_with_labelled_values()
    {
        var admin = await factory.CreateAdminClientAsync();
        var created = await admin.PostAsync(PacksUrl, new StringContent(DataPack, Encoding.UTF8, "application/json"));
        Assert.True(created.StatusCode == HttpStatusCode.Created, await created.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync("panel-datos");
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Tormenta");

        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "sorcerer", subclassIndex = Storm, level = 3 } },
            baseAbilities = new { str = 8, dex = 14, con = 14, @int = 10, wis = 10, cha = 16 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var rows = Assert.Single((await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!.Combat.Panels).Rows;

        var metamagic = Assert.Single(rows, r => r.Id == "metamagic");
        Assert.Equal(("star", "2", "Extra points"), (metamagic.Icon, metamagic.Values!["extra"], metamagic.ValueLabels!["extra"]));
        var table = Assert.Single(rows.Single(r => r.Id == "oleada").Items!);
        Assert.Equal(("panel-datos-oleada", "Oleada de ejemplo", "d20"), (table.Id, table.Name, table.Detail));
    }
}
