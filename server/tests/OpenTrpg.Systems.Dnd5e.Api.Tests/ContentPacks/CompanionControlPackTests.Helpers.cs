using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class CompanionControlPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string Id = "vinculo-ejemplo";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static JsonObject Thralls() => new()
    {
        ["creatures"] = new JsonObject { ["filter"] = new JsonObject { ["types"] = new JsonArray("undead"), ["maxChallengeRating"] = 0.25 } },
        ["group"] = new JsonObject { ["maxCount"] = "owner:prof" },
        ["turn"] = "beforeOrAfterOwner",
        ["command"] = new JsonObject { ["cost"] = "none" },
        ["sharedPerRound"] = new JsonArray(
            new JsonObject { ["key"] = "reaccion", ["label"] = "Reacción del séquito", ["count"] = 1 },
            new JsonObject { ["key"] = "adicional", ["label"] = "Acción adicional del séquito" }),
        ["withoutOrders"] = new JsonObject { ["when"] = new JsonArray("ownerIncapacitated"), ["text"] = "Texto de ejemplo: defienden tu cuerpo sin atacar." },
    };

    private static JsonObject Familiar() => new()
    {
        ["creatures"] = new JsonObject { ["filter"] = new JsonObject { ["maxChallengeRating"] = 0, ["sizes"] = new JsonArray("Tiny") } },
        ["stats"] = new JsonObject { ["attackBonus"] = "owner:spellAttack" },
        ["turn"] = "beforeOrAfterOwner",
        ["command"] = new JsonObject { ["cost"] = "ownerActionForReactionAttack", ["oncePerTurn"] = true },
        ["spellChannel"] = new JsonObject { ["excludeTouch"] = true, ["text"] = "Texto de ejemplo: lanzas a través del familiar." },
    };

    private static JsonObject Cohort() => new()
    {
        ["creatures"] = new JsonObject { ["filter"] = new JsonObject { ["types"] = new JsonArray("humanoid"), ["maxChallengeRating"] = 0.125 } },
        ["turn"] = "ownerTurn",
        ["command"] = new JsonObject { ["cost"] = "bonusAction" },
        ["withoutOrders"] = new JsonObject { ["when"] = new JsonArray("ownerIncapacitated", "ownerAbsent"), ["text"] = "Texto de ejemplo: actúa por su cuenta." },
    };

    private static JsonObject Subclass(string classIndex, string key, string name, JsonObject companion) => new()
    {
        ["extends"] = classIndex,
        ["subclasses"] = new JsonArray(new JsonObject
        {
            ["index"] = $"{Id}-{key}",
            ["name"] = name,
            ["flavor"] = "Senda de ejemplo",
            ["description"] = new JsonArray("Texto de ejemplo."),
            ["levels"] = new JsonArray(new JsonObject
            {
                ["level"] = 3,
                ["features"] = new JsonArray(new JsonObject
                {
                    ["index"] = $"{Id}-{key}-vinculo",
                    ["name"] = $"Vínculo de {name}",
                    ["description"] = new JsonArray("Texto de ejemplo."),
                    ["companion"] = companion,
                }),
            }),
        }),
    };

    private static JsonObject Pack(JsonObject? thralls = null) => new()
    {
        ["formatVersion"] = 1,
        ["id"] = Id,
        ["name"] = "Vínculos de ejemplo",
        ["version"] = "1.0.0",
        ["classes"] = new JsonArray(
            Subclass("wizard", "sequito", "Séquito", thralls ?? Thralls()),
            Subclass("warlock", "familiar", "Familiar", Familiar()),
            Subclass("fighter", "mesnada", "Mesnada", Cohort())),
    };

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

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

    private static async Task<CharacterDetailDto> OwnerAsync(CampaignScenario s, string classIndex, string key)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Dueña");
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex, subclassIndex = $"{Id}-{key}", level = 3 } },
            baseAbilities = new { str = 12, dex = 14, con = 14, @int = 16, wis = 12, cha = 16 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        return await s.Player.GetCharacterAsync(hero.Id);
    }

    private static async Task<CharacterDetailDto> OkAsync(Task<HttpResponseMessage> request)
    {
        var response = await request;
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static Task<HttpResponseMessage> AddAsync(CampaignScenario s, Guid id, string creature, string name) =>
        s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/companions", new { beastIndex = creature, name });

    private static async Task PostOkAsync(CampaignScenario s, string url, object body)
    {
        var response = await s.Dm.Client.PostAsJsonAsync(url, body);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
    }
}
