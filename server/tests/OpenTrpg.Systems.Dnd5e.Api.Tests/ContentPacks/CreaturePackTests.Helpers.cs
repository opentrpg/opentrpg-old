using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class CreaturePackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class CreaturePackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string CreaturesUrl = "/api/v1/systems/dnd5e/catalog/creatures";

    private const string Id = "menagerie-sample";

    private const string Subclass = "menagerie-sample-tradition";

    private const string Gearling = "menagerie-sample-gearling";

    private const string Homunculus = "menagerie-sample-homunculus";

    private const string Cinderwing = "menagerie-sample-cinderwing";

    private const string Mossback = "menagerie-sample-mossback";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static JsonObject Creature(string index, string name, string type, double cr) => new()
    {
        ["index"] = index,
        ["name"] = name,
        ["size"] = "Tiny",
        ["type"] = type,
        ["armorClass"] = 12,
        ["hitPoints"] = 7,
        ["speed"] = new JsonObject { ["walk"] = 20, ["fly"] = 30 },
        ["abilities"] = new JsonObject { ["str"] = 6, ["dex"] = 14, ["con"] = 10, ["int"] = 8, ["wis"] = 10, ["cha"] = 6 },
        ["challengeRating"] = cr,
        ["actions"] = new JsonArray(new JsonObject
        {
            ["name"] = "Peck",
            ["description"] = "Sample text.",
            ["attackBonus"] = 4,
            ["damage"] = new JsonArray(new JsonObject { ["dice"] = "1d4+2", ["type"] = "piercing" }),
        }),
    };

    private static JsonObject With(JsonObject creature, string key, JsonNode value)
    {
        creature[key] = value;
        return creature;
    }

    private static JsonObject Pack(JsonArray creatures) => new()
    {
        ["formatVersion"] = 1,
        ["id"] = Id,
        ["name"] = "Sample Menagerie",
        ["version"] = "1.0.0",
        ["classes"] = new JsonArray(new JsonObject
        {
            ["extends"] = "wizard",
            ["subclasses"] = new JsonArray(new JsonObject
            {
                ["index"] = Subclass,
                ["name"] = "Sample Tradition",
                ["flavor"] = "Arcane Tradition",
                ["description"] = new JsonArray("Sample text."),
                ["levels"] = new JsonArray(new JsonObject
                {
                    ["level"] = 2,
                    ["features"] = new JsonArray(new JsonObject
                    {
                        ["index"] = "menagerie-sample-familiar",
                        ["name"] = "Sample Familiar",
                        ["description"] = new JsonArray("Sample text: a familiar of a closed list."),
                        ["companion"] = new JsonObject
                        {
                            ["creatures"] = new JsonObject { ["indexes"] = new JsonArray(Gearling, Homunculus, Cinderwing) },
                            ["group"] = new JsonObject { ["maxCount"] = "3" },
                        },
                    }),
                }),
            }),
        }),
        ["creatures"] = creatures,
    };

    private static JsonArray Creatures() => new(
        With(Creature(Gearling, "Gearling", "construct", 0.25), "companionOnly", true),
        With(Creature(Homunculus, "Sample Homunculus", "construct", 0.5), "sameAs", "homunculus"),
        With(Creature(Cinderwing, "Cinderwing", "elemental", 0.25), "sameAs", "cinderwing"),
        Creature(Mossback, "Mossback", "plant", 0.125));

    private async Task<CampaignScenario> ScenarioAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            if (!(await admin.GetStringAsync(PacksUrl)).Contains($"\"{Id}\"", StringComparison.Ordinal))
            {
                var response = await admin.PostAsync(PacksUrl, Json(Pack(Creatures())));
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

    private static async Task<T> GetAsync<T>(HttpClient client, string url)
    {
        var response = await client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }

    private static async Task<CharacterDetailDto> FamiliarWizardAsync(CampaignScenario s)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Sample Witch");
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "wizard", subclassIndex = Subclass, level = 2 } },
            baseAbilities = new { str = 8, dex = 14, con = 12, @int = 16, wis = 12, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");
}
