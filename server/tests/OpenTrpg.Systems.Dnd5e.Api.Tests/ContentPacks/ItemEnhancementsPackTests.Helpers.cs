using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ItemEnhancementsPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string Id = "forja-ejemplo";

    private const string Subclass = "forja-ejemplo-senda";

    private const string Sharp = "forja-ejemplo-afilado";

    private const string Burning = "forja-ejemplo-ardiente";

    private const string Reinforced = "forja-ejemplo-reforzado";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static JsonObject Pack() => new()
    {
        ["formatVersion"] = 1,
        ["id"] = Id,
        ["name"] = "Forja de ejemplo",
        ["version"] = "1.0.0",
        ["classes"] = new JsonArray(new JsonObject
        {
            ["extends"] = "fighter",
            ["subclasses"] = new JsonArray(new JsonObject
            {
                ["index"] = Subclass,
                ["name"] = "Senda de la forja",
                ["flavor"] = "Arquetipo marcial",
                ["description"] = new JsonArray("Texto de ejemplo."),
                ["levels"] = new JsonArray(new JsonObject
                {
                    ["level"] = 3,
                    ["features"] = new JsonArray(new JsonObject
                    {
                        ["index"] = "forja-ejemplo-mano-experta",
                        ["name"] = "Mano experta",
                        ["description"] = new JsonArray("Texto de ejemplo: mejoras tus armas y armaduras."),
                        ["itemEnhancement"] = new JsonObject
                        {
                            ["optionSets"] = new JsonArray("forja-ejemplo-mejoras"),
                            ["maxPerItemByLevel"] = new JsonObject { ["3"] = 1, ["5"] = 2 },
                        },
                    }),
                }),
            }),
        }),
        ["optionSets"] = new JsonArray(new JsonObject
        {
            ["setId"] = "forja-ejemplo-mejoras",
            ["name"] = "Mejoras de ejemplo",
            ["options"] = new JsonArray(
                new JsonObject
                {
                    ["index"] = Sharp,
                    ["name"] = "Afilado",
                    ["description"] = new JsonArray("Texto de ejemplo."),
                    ["itemEffects"] = new JsonObject
                    {
                        ["appliesTo"] = new JsonArray("weapon"),
                        ["attackBonus"] = 1,
                        ["damageStep"] = 1,
                        ["addProperties"] = new JsonArray("finesse"),
                    },
                },
                new JsonObject
                {
                    ["index"] = Burning,
                    ["name"] = "Ardiente",
                    ["description"] = new JsonArray("Texto de ejemplo."),
                    ["prerequisites"] = new JsonObject { ["minLevel"] = 5, ["options"] = new JsonArray(Sharp) },
                    ["itemEffects"] = new JsonObject { ["appliesTo"] = new JsonArray("weapon"), ["damageType"] = "fire", ["damageBonus"] = 1 },
                },
                new JsonObject
                {
                    ["index"] = Reinforced,
                    ["name"] = "Reforzado",
                    ["description"] = new JsonArray("Texto de ejemplo."),
                    ["modifiers"] = new JsonArray(new JsonObject { ["kind"] = "SaveBonus", ["target"] = "con", ["value"] = 1 }),
                    ["itemEffects"] = new JsonObject
                    {
                        ["appliesTo"] = new JsonArray("armor", "shield"),
                        ["armorClassBonus"] = 1,
                        ["addProperties"] = new JsonArray("forja-ejemplo-liviano"),
                    },
                }),
        }),
        ["items"] = new JsonArray(Graft("forja-ejemplo-brazo-de-hierro", "Brazo de hierro"), Graft("forja-ejemplo-brazo-de-cobre", "Brazo de cobre")),
        ["reference"] = new JsonObject
        {
            ["armorProperties"] = new JsonArray(new JsonObject { ["index"] = "forja-ejemplo-liviano", ["name"] = "Liviano", ["description"] = new JsonArray("Propiedad ficticia.") }),
        },
    };

    private static JsonObject Graft(string index, string name) => new()
    {
        ["index"] = index,
        ["name"] = name,
        ["category"] = "MagicItem",
        ["rarity"] = "Uncommon",
        ["description"] = new JsonArray("Injerto ficticio."),
        ["effects"] = new JsonArray("Texto de ejemplo."),
        ["graft"] = new JsonObject { ["slot"] = "brazos" },
    };

    private async Task<CampaignScenario> ScenarioAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            if (!(await admin.GetStringAsync(PacksUrl)).Contains($"\"{Id}\"", StringComparison.Ordinal))
            {
                var response = await admin.PostAsync(PacksUrl, new StringContent(Pack().ToJsonString(), Encoding.UTF8, "application/json"));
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

    private static async Task<(CharacterDetailDto Hero, Guid Sword, Guid Shield)> FighterAsync(CampaignScenario s, string? subclass, int level)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Herrera");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", subclassIndex = subclass, level } },
            baseAbilities = new { str = 16, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 },
            applyRacialBonuses = false,
            proficiencies = new object[] { new { type = "Weapon", key = "martial", expertise = false } },
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        var sword = await s.Player.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync("Longsword"), quantity = 1 });
        var shield = await s.Player.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync("Shield"), quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, sword.Id, new { equipped = true })).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, shield.Id, new { equipped = true })).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        return (await s.Player.GetCharacterAsync(hero.Id), sword.Id, shield.Id);
    }

    private static Task<HttpResponseMessage> EnhanceAsync(HttpClient client, Guid characterId, Guid itemId, params string[] options) =>
        client.PutAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(characterId)}/items/{itemId}/enhancements", new { options });

    private static async Task<CharacterDetailDto> EnhanceOkAsync(HttpClient client, Guid characterId, Guid itemId, params string[] options)
    {
        var response = await EnhanceAsync(client, characterId, itemId, options);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
