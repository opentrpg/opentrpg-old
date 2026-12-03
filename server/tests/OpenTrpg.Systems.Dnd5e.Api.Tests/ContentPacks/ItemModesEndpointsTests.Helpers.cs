using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks.SheetRulesPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ItemModesEndpointsTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private async Task<CampaignScenario> ScenarioAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            var packs = await admin.GetFromJsonAsync<JsonArray>(PacksUrl);
            if (!packs!.Any(p => p!["id"]!.GetValue<string>() == Id))
            {
                var response = await admin.PostAsync(PacksUrl, Json(Build()));
                Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
            }
        }
        finally
        {
            ImportLock.Release();
        }

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(Id);
        return s;
    }

    private static async Task<Guid> DraftAsync(CampaignScenario s, int str)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", subclassIndex = (string?)null, level = 1 } },
            baseAbilities = new { str, dex = 12, con = 12, @int = 10, wis = 10, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return character.Id;
    }

    private static JsonObject ConditionPack(string id, string mode) => new()
    {
        ["formatVersion"] = 1,
        ["id"] = id,
        ["name"] = "Modos de ejemplo",
        ["version"] = "1.0.0",
        ["feats"] = new JsonArray(new JsonObject
        {
            ["index"] = $"{id}-golpe",
            ["name"] = "Golpe de ejemplo",
            ["description"] = new JsonArray("Dote ficticia."),
            ["modifiers"] = new JsonArray(new JsonObject { ["kind"] = "DamageBonus", ["value"] = 2, ["condition"] = new JsonObject { ["itemMode"] = mode } }),
        }),
        ["items"] = new JsonArray(ModeItem(id)),
    };

    private static JsonObject ModeItem(string id) => new()
    {
        ["index"] = $"{id}-martillo",
        ["name"] = "Martillo de ejemplo",
        ["defaultMode"] = "cabeza",
        ["modes"] = new JsonArray(ModeEntry("cabeza", "1d8"), ModeEntry("mango", "1d4")),
    };

    private static JsonObject ModeEntry(string key, string damage) => new()
    {
        ["key"] = key,
        ["name"] = key,
        ["weapon"] = new JsonObject { ["category"] = "martial", ["range"] = "melee", ["damage"] = damage, ["damageType"] = "bludgeoning" },
    };

    private static async Task<List<string>> ImportErrorsAsync(HttpClient admin, JsonObject pack)
    {
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        using var document = JsonDocument.Parse(body);
        return document.RootElement.TryGetProperty("errors", out var errors) && errors.ValueKind == JsonValueKind.Array
            ? errors.EnumerateArray().Select(e => e.GetString()!).ToList()
            : [body];
    }

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");
}
