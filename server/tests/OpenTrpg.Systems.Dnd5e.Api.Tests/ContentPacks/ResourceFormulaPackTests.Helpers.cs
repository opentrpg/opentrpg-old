using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ResourceFormulaPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string Pool = "formula-ejemplo-reserva";
    private const string Strike = "formula-ejemplo-golpe";
    private const string Die = "formula-ejemplo-dado";
    private const string Subclass = "formula-ejemplo-vigia";

    private static JsonObject Resource(string key, string name, string extra) =>
        JsonNode.Parse($$"""{ "key": "{{key}}", "name": "{{name}}", {{extra}} }""")!.AsObject();

    private static JsonObject Pack() => Pack(
        [
            Feature("formula-ejemplo-f-reserva", Resource(Pool, "Reserva", """ "max": "5*classLevel", "recharge": "ShortRest", "regain": "Half", "spend": { "max": "5*proficiencyBonus", "onMiss": "Keep" } """)),
            Feature("formula-ejemplo-f-golpe", Resource(Strike, "Golpe", """ "max": 1, "recharge": "Initiative", "dice": "2d6" """)),
            Feature("formula-ejemplo-f-dado", Resource(Die, "Dado", """ "max": 3, "recharge": "ShortRest", "regain": "1", "dice": "1d6", "diceByLevel": { "5": "1d8+mod:str" }, "scale": "classLevel:fighter" """)),
            Feature("formula-ejemplo-f-reglas", null, JsonNode.Parse("""
                [
                  { "kind": "ArmorClassFormula", "value": { "byLevel": { "3": 17, "5": 18, "10": 19, "18": 20 }, "scale": "classLevel:fighter" }, "allowShield": false },
                  { "kind": "CriticalRange", "target": "weapon", "value": { "byLevel": { "3": 19, "5": 18 } } },
                  { "kind": "MartialArts", "dieByLevel": { "3": "d6", "5": "d8", "11": "d10", "17": "d12" }, "scale": "classLevel:fighter" }
                ]
                """)!.AsArray()),
        ]);

    private static JsonObject Feature(string index, JsonObject? resource, JsonArray? modifiers = null)
    {
        var feature = new JsonObject { ["index"] = index, ["name"] = $"Rasgo {index}", ["description"] = new JsonArray("Texto de ejemplo.") };
        if (resource is not null)
        {
            feature["resource"] = resource;
        }

        if (modifiers is not null)
        {
            feature["modifiers"] = modifiers;
        }

        return feature;
    }

    private static JsonObject Pack(JsonArray features) => new()
    {
        ["formatVersion"] = 1,
        ["id"] = "formula-ejemplo",
        ["name"] = "Fórmulas de ejemplo",
        ["version"] = "1.0.0",
        ["classes"] = new JsonArray(new JsonObject
        {
            ["extends"] = "fighter",
            ["subclasses"] = new JsonArray(new JsonObject
            {
                ["index"] = Subclass,
                ["name"] = "Vigía de ejemplo",
                ["flavor"] = "Arquetipo marcial",
                ["description"] = new JsonArray("Texto de ejemplo."),
                ["levels"] = new JsonArray(new JsonObject { ["level"] = 3, ["features"] = features }),
            }),
        }),
    };

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private async Task<CampaignScenario> ImportedAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync(PacksUrl, Json(Pack()));
        Assert.True(import.StatusCode == HttpStatusCode.Created, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        return s;
    }

    private static async Task<CharacterDetailDto> LevelAsync(CampaignScenario s, Guid id, int level)
    {
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", subclassIndex = Subclass, level } },
            baseAbilities = new { str = 16, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static Task<HttpResponseMessage> SpendAsync(CampaignScenario s, Guid id, Guid resourceId, int amount) =>
        s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/resources/{resourceId}/spend", new { amount });

    private async Task<string> RejectedAsync(JsonObject pack)
    {
        var admin = await factory.CreateAdminClientAsync();
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        return await response.Content.ReadAsStringAsync();
    }

    private static JsonSerializerOptions Options => new(JsonSerializerDefaults.Web);
}
