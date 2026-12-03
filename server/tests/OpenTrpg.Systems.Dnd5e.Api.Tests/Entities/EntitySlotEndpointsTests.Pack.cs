using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Entities;

public partial class EntitySlotEndpointsTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string PackId = "talleres-ejemplo";

    private const string Subclass = "talleres-ejemplo-senda";

    private const string Vehicle = "talleres-ejemplo-armazon";

    private const string Cabin = "talleres-ejemplo-cabina";

    private const string Legs = "talleres-ejemplo-patas";

    private const string Coupling = "talleres-ejemplo-acople";

    private const string Pneumatic = "talleres-ejemplo-neumatica";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static JsonObject VehicleRule() => new()
    {
        ["key"] = Vehicle,
        ["kind"] = "vehicle",
        ["name"] = "Armazón de ejemplo",
        ["types"] = new JsonArray("construct"),
        ["statBlock"] = new JsonObject
        {
            ["size"] = "Large", ["armorClass"] = "13+owner:mod:int", ["hitPoints"] = "10*owner:classLevel",
            ["speed"] = new JsonObject { ["walk"] = 35 }, ["abilities"] = new JsonObject { ["str"] = 17, ["dex"] = 17, ["con"] = 18 },
        },
        ["seats"] = new JsonArray(new JsonObject
        {
            ["key"] = "mando", ["role"] = "pilot", ["sizes"] = new JsonArray("Small", "Medium"), ["cover"] = "total",
            ["enter"] = new JsonObject { ["cost"] = "halfMovement" },
        }),
        ["control"] = new JsonObject
        {
            ["attackAbility"] = new JsonObject { ["from"] = "pilot", ["choose"] = new JsonArray("str", "dex", "int") },
            ["text"] = "Acts on its pilot's turn.",
            ["localized"] = new JsonObject { ["es"] = new JsonObject { ["text"] = "Actúa en el turno del piloto." } },
        },
        ["slots"] = new JsonArray(new JsonObject
        {
            ["key"] = "brazo", ["name"] = "Brazo de ejemplo", ["localized"] = new JsonObject { ["es"] = new JsonObject { ["name"] = "Brazo traducido" } }, ["count"] = 2, ["wieldAs"] = "twoHanded", ["proficient"] = true,
            ["allowed"] = new JsonObject { ["kinds"] = new JsonArray("weapon"), ["categories"] = new JsonArray("martial") },
            ["reload"] = new JsonArray(
                new JsonObject { ["actionKind"] = "action" },
                new JsonObject { ["actionKind"] = "action", ["count"] = 2, ["whenProperty"] = "heavy" }),
        }),
        ["slotLimits"] = new JsonArray(new JsonObject { ["range"] = "ranged", ["max"] = 1 }),
        ["changeWindow"] = "longRest",
        ["replacement"] = new JsonObject { ["cost"] = new JsonObject { ["amount"] = 400, ["currency"] = "gp" } },
    };

    private static JsonObject Upgrade(string index, string name, JsonObject upgrade)
    {
        upgrade["entity"] = Vehicle;
        return new JsonObject
        {
            ["index"] = index, ["name"] = name, ["description"] = new JsonArray("Texto de ejemplo."), ["entityUpgrade"] = upgrade,
            ["localized"] = new JsonObject { ["es"] = new JsonObject { ["name"] = name + " traducida" } },
        };
    }

    private static JsonObject Pack(JsonObject vehicle) => new()
    {
        ["formatVersion"] = 1,
        ["id"] = PackId,
        ["name"] = "Talleres de ejemplo",
        ["version"] = "1.0.0",
        ["classes"] = new JsonArray(new JsonObject
        {
            ["extends"] = "fighter",
            ["subclasses"] = new JsonArray(new JsonObject
            {
                ["index"] = Subclass,
                ["name"] = "Senda de ejemplo",
                ["flavor"] = "Arquetipo marcial",
                ["description"] = new JsonArray("Texto de ejemplo."),
                ["levelChoices"] = new JsonArray(new JsonObject
                {
                    ["level"] = 3, ["key"] = "mejoras", ["name"] = "Mejoras", ["kind"] = "OptionSet", ["setId"] = "talleres-ejemplo-mejoras", ["choose"] = 4,
                }),
                ["levels"] = new JsonArray(new JsonObject
                {
                    ["level"] = 3,
                    ["features"] = new JsonArray(new JsonObject
                    {
                        ["index"] = "talleres-ejemplo-taller", ["name"] = "Taller de ejemplo", ["description"] = new JsonArray("Texto de ejemplo."), ["entity"] = vehicle,
                    }),
                }),
            }),
        }),
        ["optionSets"] = new JsonArray(new JsonObject
        {
            ["setId"] = "talleres-ejemplo-mejoras",
            ["name"] = "Mejoras de ejemplo",
            ["options"] = new JsonArray(
                Upgrade(Cabin, "Cabina de ejemplo", new JsonObject
                {
                    ["statBlock"] = new JsonObject { ["speed"] = new JsonObject { ["climb"] = 20 }, ["senses"] = new JsonObject { ["darkvision"] = 60 } },
                    ["modifiers"] = new JsonArray(new JsonObject { ["kind"] = "ArmorClassBonus", ["value"] = 1 }),
                }),
                Upgrade(Legs, "Patas de ejemplo", new JsonObject
                {
                    ["toggles"] = new JsonArray(new JsonObject { ["key"] = "plegado", ["name"] = "Plegado", ["localized"] = new JsonObject { ["es"] = new JsonObject { ["name"] = "Plegado traducido" } }, ["size"] = "Medium", ["blocksEntering"] = true }),
                }),
                Upgrade(Coupling, "Acople de ejemplo", new JsonObject
                {
                    ["resource"] = new JsonObject { ["key"] = Coupling, ["name"] = "Acople", ["max"] = 1, ["recharge"] = "ShortRest" },
                }),
                Upgrade(Pneumatic, "Neumática de ejemplo", new JsonObject
                {
                    ["installedEnhancement"] = new JsonObject
                    {
                        ["modifiers"] = new JsonArray(new JsonObject { ["kind"] = "DamageBonus", ["value"] = 2 }),
                        ["properties"] = new JsonArray("empuje-ejemplo"),
                        ["text"] = "Empuja al objetivo.",
                    },
                })),
        }),
    };

    private async Task<CampaignScenario> ScenarioAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            if (!(await admin.GetStringAsync(PacksUrl)).Contains($"\"{PackId}\"", StringComparison.Ordinal))
            {
                var response = await admin.PostAsync(PacksUrl, new StringContent(Pack(VehicleRule()).ToJsonString(), Encoding.UTF8, "application/json"));
                Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
            }
        }
        finally
        {
            ImportLock.Release();
        }

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(PackId);
        return s;
    }

    private static async Task<CharacterDetailDto> MechanicAsync(CampaignScenario s)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Mecánica");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            raceIndex = "human",
            classes = new[] { new { classIndex = "fighter", subclassIndex = (string?)null, level = 2 } },
            baseAbilities = new { str = 14, dex = 12, con = 14, @int = 16, wis = 10, cha = 8 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        return await ContentPackCreationTests.ApplyAsync(s.Player, hero.Id, new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[]
            {
                new { key = "subclass", selected = new[] { Subclass } },
                new { key = "mejoras", selected = new[] { Cabin, Legs, Coupling, Pneumatic } },
            },
        });
    }

    private static string Url(Guid characterId) => $"{ItemTestHelpers.Dnd5eCharacterUrl(characterId)}/entities";

    private static async Task<T> OkAsync<T>(Task<HttpResponseMessage> call)
    {
        var response = await call;
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }

    private static Task<HttpResponseMessage> InstallAsync(SignedInUser user, Guid ownerId, Guid entityId, Guid itemId) =>
        user.Client.PostAsJsonAsync($"{Url(ownerId)}/{entityId}/slots/brazo/install", new { itemId });

    private static async Task<Guid> AddAsync(CampaignScenario s, Guid heroId, string name) =>
        (await s.Dm.AddItemAsync(heroId, new { templateId = await s.Dm.SrdItemIdAsync(name), quantity = 1 })).Id;
}
