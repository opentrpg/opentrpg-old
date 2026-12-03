using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ItemUsesPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string Id = "usos-ejemplo";

    private const string Subclass = "usos-ejemplo-senda";

    private const string Coupling = "usos-ejemplo-acople";

    private const string Wand = "Varita de ejemplo";

    private const string Charm = "Amuleto de ejemplo";

    private const string Rope = "Cuerda de ejemplo";

    private const string Lantern = "Linterna de ejemplo";

    private const string CouplingText = "Recupera su uso al recibir mantenimiento.";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static JsonObject Pack() => new()
    {
        ["formatVersion"] = 1,
        ["id"] = Id,
        ["name"] = "Usos de ejemplo",
        ["version"] = "1.0.0",
        ["classes"] = new JsonArray(new JsonObject
        {
            ["extends"] = "fighter",
            ["subclasses"] = new JsonArray(new JsonObject
            {
                ["index"] = Subclass,
                ["name"] = "Senda de los usos",
                ["flavor"] = "Arquetipo marcial",
                ["description"] = new JsonArray("Texto de ejemplo."),
                ["levels"] = new JsonArray(new JsonObject
                {
                    ["level"] = 3,
                    ["features"] = new JsonArray(new JsonObject
                    {
                        ["index"] = "usos-ejemplo-taller",
                        ["name"] = "Taller",
                        ["description"] = new JsonArray("Texto de ejemplo."),
                        ["itemEnhancement"] = new JsonObject
                        {
                            ["optionSets"] = new JsonArray("usos-ejemplo-mejoras"),
                            ["maxPerItemByLevel"] = new JsonObject { ["3"] = 2 },
                        },
                    }),
                }),
            }),
        }),
        ["optionSets"] = new JsonArray(new JsonObject
        {
            ["setId"] = "usos-ejemplo-mejoras",
            ["name"] = "Mejoras de ejemplo",
            ["options"] = new JsonArray(
                Option(Coupling, "Acople", new JsonObject { ["max"] = 1, ["recharge"] = "ShortRest" }),
                Option("usos-ejemplo-engranaje", "Engranaje", new JsonObject { ["max"] = 2, ["recharge"] = "Custom", ["rechargeText"] = CouplingText }),
                Option("usos-ejemplo-filo", "Filo", null)),
        }),
        ["items"] = new JsonArray(
            Item(Wand, "MagicItem", new JsonObject { ["max"] = 3, ["recharge"] = "ShortRest" }),
            Item(Charm, "MagicItem", new JsonObject { ["max"] = 1, ["recharge"] = "Day" }),
            Item(Rope, "AdventuringGear", new JsonObject { ["max"] = 2, ["recharge"] = "LongRest" }),
            Item(Lantern, "MagicItem", new JsonObject { ["max"] = 4, ["recharge"] = "ShortRest", ["regain"] = "2" })),
    };

    private static JsonObject Option(string index, string name, JsonObject? uses)
    {
        var effects = new JsonObject { ["appliesTo"] = new JsonArray("weapon"), ["attackBonus"] = 1 };
        if (uses is not null)
        {
            effects["uses"] = uses;
        }

        return new JsonObject { ["index"] = index, ["name"] = name, ["description"] = new JsonArray("Texto de ejemplo."), ["itemEffects"] = effects };
    }

    private static JsonObject Item(string name, string category, JsonObject uses) => new()
    {
        ["index"] = $"usos-ejemplo-{name.Split(' ')[0].ToLowerInvariant()}",
        ["name"] = name,
        ["category"] = category,
        ["description"] = new JsonArray("Objeto ficticio."),
        ["uses"] = uses,
    };

    private async Task<CampaignScenario> ScenarioAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            if (!(await admin.GetStringAsync(PacksUrl)).Contains($"\"{Id}\"", StringComparison.Ordinal))
            {
                var response = await admin.PostAsync(PacksUrl, Json(Pack()));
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

    private static async Task<Guid> ItemIdAsync(CampaignScenario s, string name)
    {
        var page = await s.Player.Client.GetFromJsonAsync<PagedResult<ItemSummaryDto>>(
            $"/api/v1/systems/dnd5e/catalog/items?search={Uri.EscapeDataString(name)}&pageSize=50&campaignId={s.CampaignId}");
        return page!.Items.First(i => i.Name == name).Id;
    }

    private static async Task<CharacterDetailDto> FighterAsync(CampaignScenario s, string? subclass)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Mecánica");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", subclassIndex = subclass, level = 3 } },
            baseAbilities = new { str = 16, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        return await s.Player.GetCharacterAsync(hero.Id);
    }

    private static async Task<InventoryDto> UseAsync(CampaignScenario s, Guid characterId, Guid itemId)
    {
        var response = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.InventoryUrl(characterId)}/{itemId}/use", new { amount = 1 });
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<InventoryDto>())!;
    }

    private static async Task PartyAsync(CampaignScenario s, string path, object body)
    {
        var response = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/{path}", body);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
    }

    private static async Task<List<string>> ImportErrorsAsync(HttpClient admin, JsonObject pack)
    {
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        using var document = JsonDocument.Parse(body);
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");
}
