using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class OptionCostAndExpertisePackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string Techniques = "artes-ejemplo-tecnicas";

    private const string CalmStrike = "artes-ejemplo-golpe-sereno";

    private const string Domain = "artes-ejemplo-dominio";

    private const string Scholar = "artes-ejemplo-erudito";

    private static JsonObject Pack() => JsonSerializer.SerializeToNode(new
    {
        formatVersion = 1,
        id = "artes-ejemplo",
        name = "Artes de Ejemplo",
        version = "1.0.0",
        optionSets = new object[]
        {
            new
            {
                setId = Techniques,
                name = "Técnicas de ejemplo",
                options = new object[]
                {
                    new { index = CalmStrike, name = "Golpe sereno", description = new[] { "Texto de ejemplo." }, cost = new { resource = "ki", amount = 2 }, localized = new { es = new { name = "Golpe sereno traducido" } } },
                    new { index = "artes-ejemplo-paso-veloz", name = "Paso veloz", description = new[] { "Texto de ejemplo." }, cost = new { resource = "ki", amount = 1 } },
                    new
                    {
                        index = "artes-ejemplo-foco-interior",
                        name = "Foco interior",
                        description = new[] { "Texto de ejemplo." },
                        resource = new { key = "artes-ejemplo-concentracion", name = "Concentración", max = 3, recharge = "ShortRest" },
                    },
                    new { index = "artes-ejemplo-golpe-centrado", name = "Golpe centrado", description = new[] { "Texto de ejemplo." }, cost = new { resource = "artes-ejemplo-concentracion", amount = 1 } },
                },
            },
        },
        classes = new object[]
        {
            new
            {
                extends = "monk",
                levelChoices = new object[]
                {
                    new { level = 2, key = "tecnica-ejemplo", name = "Técnica", kind = "OptionSet", setId = Techniques, choose = 1 },
                    new { level = 2, key = "herramienta-ejemplo", name = "Herramienta", kind = "Tool", choose = 1, from = new[] { "thieves-tools", "lute" }, note = "Nota del paquete." },
                },
            },
            new
            {
                extends = "cleric",
                subclasses = new[]
                {
                    new
                    {
                        index = Domain,
                        name = "Dominio del Saber de Ejemplo",
                        description = new[] { "Texto de ejemplo." },
                        levels = new[] { new { level = 1, grants = new { skills = new[] { "arcana", "nature" } } } },
                        levelChoices = new[]
                        {
                            new { level = 1, key = "pericia-dominio", name = "Pericia del dominio", kind = "Expertise", choose = 2, from = new[] { "arcana", "nature" } },
                        },
                    },
                },
            },
            new
            {
                extends = "fighter",
                subclasses = new[]
                {
                    new
                    {
                        index = Scholar,
                        name = "Erudito de Ejemplo",
                        description = new[] { "Texto de ejemplo." },
                        levelChoices = new object[]
                        {
                            new { level = 3, key = "idioma-erudito", name = "Idioma", kind = "Language", choose = 1, after = "habilidad-erudito" },
                            new { level = 3, key = "pericia-erudito", name = "Pericia", kind = "Expertise", choose = 1 },
                            new { level = 3, key = "habilidad-erudito", name = "Habilidad", kind = "Skill", choose = 1, from = new[] { "arcana", "history" } },
                        },
                    },
                },
            },
        },
    })!.AsObject();

    private async Task ImportAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        if ((await admin.GetStringAsync(PacksUrl)).Contains("artes-ejemplo", StringComparison.Ordinal))
        {
            return;
        }

        var import = await admin.PostAsync(PacksUrl, Json(Pack()));
        Assert.True(import.StatusCode == HttpStatusCode.Created, await import.Content.ReadAsStringAsync());
    }

    private static JsonObject Renamed(string id)
    {
        var text = Pack().ToJsonString().Replace("artes-ejemplo", id, StringComparison.Ordinal);
        var pack = JsonNode.Parse(text)!.AsObject();
        pack["classes"]![0]!["levelChoices"]![0]!["key"] = $"tecnica-{id}";
        return pack;
    }

    private static string SkillKey(string key) => key.StartsWith("skill-", StringComparison.Ordinal) ? key["skill-".Length..] : key;

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task<List<string>> ImportErrorsAsync(HttpClient admin, JsonNode pack)
    {
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        using var document = JsonDocument.Parse(body);
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static async Task<CharacterDetailDto> LevelAsync(CampaignScenario s, string classIndex, string? subclass, int level, string name, string[]? languages = null)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, name);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex, subclassIndex = subclass, level } },
            baseAbilities = new { str = 14, dex = 14, con = 14, @int = 12, wis = 16, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        if (languages is { Length: > 0 })
        {
            var spoken = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
            {
                proficiencies = languages.Select(l => new { type = "Language", key = l, expertise = false, source = "Race" }).ToArray(),
            });
            Assert.True(spoken.StatusCode == HttpStatusCode.OK, await spoken.Content.ReadAsStringAsync());
        }

        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { hero.Id } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
        return await s.Player.GetCharacterAsync(hero.Id);
    }

    private static async Task<LevelUpPlanDto> PlanAsync(SignedInUser actor, Guid id)
    {
        var response = await actor.Client.GetAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up");
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<LevelUpPlanDto>())!;
    }

    private static Task<HttpResponseMessage> PostLevelUpAsync(SignedInUser actor, Guid id, int hitPoints, params object[] choices) =>
        actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up", new { hitPointsRolled = hitPoints, choices });

    private static async Task<CharacterDetailDto> ApplyAsync(SignedInUser actor, Guid id, int hitPoints, params object[] choices)
    {
        var response = await PostLevelUpAsync(actor, id, hitPoints, choices);
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.OK, body);
        return JsonSerializer.Deserialize<CharacterDetailDto>(body, new JsonSerializerOptions(JsonSerializerDefaults.Web))!;
    }
}
