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

public partial class CompanionsPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string Id = "sequito-ejemplo";

    private const string Subclass = "sequito-ejemplo-tradicion";

    private const string Puppet = "sequito-ejemplo-titere";

    private const string Shade = "sequito-ejemplo-penumbra";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static JsonObject Companion() => new()
    {
        ["creatures"] = new JsonObject { ["indexes"] = new JsonArray(Puppet, Shade) },
        ["abilityChoice"] = new JsonObject { ["key"] = "foco", ["from"] = new JsonArray("int", "wis") },
        ["stats"] = new JsonObject
        {
            ["hitPoints"] = "self:hp+owner:classLevel+owner:mod:int",
            ["armorClass"] = "self:ac+1",
            ["saves"] = "owner:prof",
            ["attackBonus"] = "owner:prof+owner:mod:$foco",
            ["damageBonus"] = "owner:mod:$foco",
        },
        ["growth"] = new JsonObject { ["featuresByLevel"] = new JsonObject { ["2"] = "Texto de ejemplo: obedecen órdenes sencillas.", ["6"] = "Texto de ejemplo: actúan por su cuenta." } },
        ["group"] = new JsonObject { ["maxCount"] = "owner:prof", ["challengeBudget"] = new JsonObject { ["byLevel"] = new JsonObject { ["2"] = 0.5, ["6"] = 1 } } },
    };

    private static JsonObject Creature(string index, string name, string type, double cr, int hitPoints) => new()
    {
        ["index"] = index,
        ["name"] = name,
        ["size"] = "Small",
        ["type"] = type,
        ["alignment"] = "unaligned",
        ["armorClass"] = 12,
        ["hitPoints"] = hitPoints,
        ["hitDice"] = "3d6",
        ["speed"] = new JsonObject { ["walk"] = 30, ["fly"] = new JsonObject { ["value"] = 40, ["tags"] = new JsonArray("hover") } },
        ["abilities"] = new JsonObject { ["str"] = 14, ["dex"] = 12, ["con"] = 10, ["int"] = 3, ["wis"] = 8, ["cha"] = 1 },
        ["passivePerception"] = 9,
        ["challengeRating"] = cr,
        ["xp"] = 50,
        ["actions"] = new JsonArray(new JsonObject
        {
            ["name"] = "Golpe",
            ["description"] = "Texto de ejemplo.",
            ["attackBonus"] = 3,
            ["damage"] = new JsonArray(new JsonObject { ["dice"] = "1d6+1", ["type"] = "bludgeoning" }),
        }),
    };

    private static JsonObject Pack(JsonNode companion) => new()
    {
        ["formatVersion"] = 1,
        ["id"] = Id,
        ["name"] = "Séquito de ejemplo",
        ["version"] = "1.0.0",
        ["classes"] = new JsonArray(new JsonObject
        {
            ["extends"] = "wizard",
            ["subclasses"] = new JsonArray(new JsonObject
            {
                ["index"] = Subclass,
                ["name"] = "Tradición de ejemplo",
                ["flavor"] = "Tradición arcana",
                ["description"] = new JsonArray("Texto de ejemplo."),
                ["levels"] = new JsonArray(new JsonObject
                {
                    ["level"] = 2,
                    ["features"] = new JsonArray(new JsonObject
                    {
                        ["index"] = "sequito-ejemplo-sequito",
                        ["name"] = "Séquito",
                        ["description"] = new JsonArray("Texto de ejemplo: criaturas a tus órdenes."),
                        ["companion"] = companion,
                    }),
                }),
            }),
        }),
        ["creatures"] = new JsonArray(
            Creature(Puppet, "Títere", "construct", 0.25, 10),
            Creature(Shade, "Penumbra", "undead", 0.5, 12)),
    };

    private async Task<CampaignScenario> ScenarioAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            if (!(await admin.GetStringAsync(PacksUrl)).Contains($"\"{Id}\"", StringComparison.Ordinal))
            {
                var response = await admin.PostAsync(PacksUrl, Json(Pack(Companion())));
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

    private static async Task<CharacterDetailDto> WizardAsync(CampaignScenario s, int level)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Titiritera");
        await PatchAsync(s, hero.Id, level);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        return await s.Player.GetCharacterAsync(hero.Id);
    }

    private static async Task<CharacterDetailDto> PatchAsync(CampaignScenario s, Guid id, int level)
    {
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new
        {
            classes = new[] { new { classIndex = "wizard", subclassIndex = Subclass, level } },
            baseAbilities = new { str = 8, dex = 14, con = 12, @int = 16, wis = 12, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static Task<HttpResponseMessage> AddAsync(HttpClient client, Guid id, string beastIndex, string name, string? ability = "int") =>
        client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/companions", new { beastIndex, name, ability });

    private static async Task<CharacterDetailDto> AddOkAsync(HttpClient client, Guid id, string beastIndex, string name, string ability = "int")
    {
        var response = await AddAsync(client, id, beastIndex, name, ability);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");
}
