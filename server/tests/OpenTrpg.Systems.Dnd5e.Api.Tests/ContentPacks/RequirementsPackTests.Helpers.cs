using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class RequirementsPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string Set = "reqs-ejemplo-maniobras";

    private const string Subclass = "reqs-ejemplo-camino";

    private const string Trigger = "Cuando una criatura que ves te impacta";

    private static object Opt(string index, object? prerequisites = null, string? text = null, string? trigger = null) => new Dictionary<string, object?>
    {
        ["index"] = $"reqs-ejemplo-{index}",
        ["name"] = $"Maniobra {index}",
        ["description"] = new[] { "Texto de ejemplo." },
        ["prerequisites"] = prerequisites,
        ["prerequisitesText"] = text,
        ["trigger"] = trigger,
    }.Where(p => p.Value is not null).ToDictionary();

    private static JsonObject Pack() => JsonSerializer.SerializeToNode(new
    {
        formatVersion = 1,
        id = "reqs-ejemplo",
        name = "Requisitos de Ejemplo",
        version = "1.0.0",
        optionSets = new object[]
        {
            new
            {
                setId = Set,
                name = "Maniobras de ejemplo",
                options = new[]
                {
                    Opt("libre", trigger: Trigger),
                    Opt("nivel", new { minLevel = 5 }),
                    Opt("fuerza", new { abilities = new { str = 13 } }),
                    Opt("alterna", new { anyOf = new object[] { new { abilities = new { @int = 16 } }, new { abilities = new { wis = 16 } } } }),
                    Opt("alterna-no", new { anyOf = new object[] { new { abilities = new { @int = 18 } }, new { abilities = new { cha = 18 } } } }),
                    Opt("cadena", new { options = new[] { "reqs-ejemplo-libre" } }),
                    Opt("raza", new { races = new[] { "elf" } }),
                    Opt("arcana", new { spellcasting = true }),
                    Opt("pesada", new { proficiency = new { armor = new[] { "heavy" } } }),
                    Opt("lanzador", new { classFeature = "spellcasting" }),
                    Opt("senda", new { subclasses = new[] { Subclass } }),
                    Opt("narrativa", text: "Prerequisite: haber cruzado el mar de ejemplo."),
                },
            },
        },
        feats = new object[]
        {
            new { index = "reqs-ejemplo-dote", name = "Dote de ejemplo", description = new[] { "Texto de ejemplo." }, trigger = Trigger, prerequisites = new { abilities = new { str = 13 } } },
        },
        spells = new object[]
        {
            new
            {
                index = "reqs-ejemplo-chispa", name = "Chispa de ejemplo", level = 1, school = "evocation",
                castingTime = "1 reaction", range = "60 feet", duration = "Concentration, up to 1 minute",
                components = new[] { "V" }, description = new[] { "Texto de ejemplo." }, classes = new[] { "wizard" }, trigger = Trigger,
            },
            new
            {
                index = "reqs-ejemplo-rito", name = "Rito de ejemplo", level = 1, school = "divination",
                castingTime = "10 minutes (ritual)", range = "Self", duration = "1 hour",
                components = new[] { "V" }, description = new[] { "Texto de ejemplo." }, classes = new[] { "wizard" },
            },
            new
            {
                index = "reqs-ejemplo-foco", name = "Foco de ejemplo", level = 1, school = "abjuration",
                castingTime = "1 action", range = "Self", duration = "1 minute", concentration = true, ritual = true,
                components = new[] { "V" }, description = new[] { "Texto de ejemplo." }, classes = new[] { "wizard" },
            },
        },
        classes = new object[]
        {
            new
            {
                extends = "fighter",
                levelChoices = new object[]
                {
                    new { level = 3, key = "maniobra-ejemplo", name = "Maniobra", kind = "OptionSet", setId = Set, choose = 1 },
                },
                subclasses = new[]
                {
                    new
                    {
                        index = Subclass,
                        name = "Senda de Ejemplo",
                        description = new[] { "Texto de ejemplo." },
                        levels = new object[]
                        {
                            new { level = 3, features = new[] { new { index = "reqs-ejemplo-reflejo", name = "Reflejo de ejemplo", trigger = Trigger, description = new[] { "Texto de ejemplo." } } } },
                            new { level = 7, features = new[] { new { index = "reqs-ejemplo-maestria", name = "Maestría de ejemplo", description = new[] { "Texto de ejemplo." } } } },
                        },
                    },
                },
            },
        },
    })!.AsObject();

    private async Task ImportAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        if ((await admin.GetStringAsync(PacksUrl)).Contains("reqs-ejemplo", StringComparison.Ordinal))
        {
            return;
        }

        var import = await admin.PostAsync(PacksUrl, Json(Pack()));
        Assert.True(import.StatusCode == HttpStatusCode.Created, await import.Content.ReadAsStringAsync());
    }

    private static JsonObject Renamed(string id)
    {
        var text = Pack().ToJsonString().Replace("reqs-ejemplo", id, StringComparison.Ordinal);
        var pack = JsonNode.Parse(text)!.AsObject();
        pack["classes"]![0]!["levelChoices"]![0]!["key"] = $"maniobra-{id}";
        return pack;
    }

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task<List<string>> ImportErrorsAsync(HttpClient admin, JsonNode pack)
    {
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        using var document = JsonDocument.Parse(body);
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static async Task<T> GetAsync<T>(HttpClient client, string url)
    {
        var response = await client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<T>(JsonSerializerOptions.Web))!;
    }

    private static async Task<CharacterDetailDto> LevelAsync(CampaignScenario s, string? subclass, int level, string name)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, name);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", subclassIndex = subclass, level } },
            baseAbilities = new { str = 14, dex = 14, con = 14, @int = 12, wis = 16, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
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

    private static async Task<CharacterDetailDto> ApplyAsync(SignedInUser actor, Guid id, int hitPoints, params object[] choices)
    {
        var response = await actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up", new { hitPointsRolled = hitPoints, choices });
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.OK, body);
        return JsonSerializer.Deserialize<CharacterDetailDto>(body, new JsonSerializerOptions(JsonSerializerDefaults.Web))!;
    }
}
