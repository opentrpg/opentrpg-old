using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed partial class GeneratedLevelChoicesPackTests
{
    private const string PackId = "example";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static bool _imported;

    private static JsonArray Levels(Func<int, JsonObject>? extra = null)
    {
        var levels = new JsonArray();
        for (var level = 1; level <= 20; level++)
        {
            levels.Add(extra?.Invoke(level) ?? new JsonObject { ["level"] = level });
        }

        return levels;
    }

    private static JsonObject BaseClass(string index, string name) => new()
    {
        ["index"] = index,
        ["name"] = name,
        ["hitDie"] = 8,
        ["savingThrows"] = new JsonArray("int", "con"),
        ["skillChoices"] = new JsonObject { ["choose"] = 2, ["from"] = new JsonArray("arcana", "history", "insight") },
        ["description"] = new JsonArray("Fictitious class."),
        ["multiclassing"] = new JsonObject(),
    };

    private static JsonObject Tinkerer()
    {
        var tinkerer = BaseClass("example-tinkerer", "Tinkerer");
        tinkerer["spellcastingAbility"] = "int";
        tinkerer["multiclassSpellcasting"] = "none";
        tinkerer["spellPreparation"] = "known";
        tinkerer["spellList"] = new JsonArray(new JsonObject { ["class"] = "wizard" });
        tinkerer["levels"] = Levels(level => new JsonObject { ["level"] = level, ["cantripsKnown"] = level == 1 ? 2 : 3 });
        return tinkerer;
    }

    private static JsonObject Duelist(string index, JsonObject? replace)
    {
        var duelist = BaseClass(index, "Duelist");
        duelist["levels"] = Levels();
        duelist["levelChoices"] = new JsonArray(new JsonObject
        {
            ["level"] = 2,
            ["key"] = "style",
            ["name"] = "Style",
            ["kind"] = "OptionSet",
            ["setId"] = "fighting-styles",
            ["choose"] = 1,
            ["note"] = "One more style.",
            ["localized"] = new JsonObject { ["es"] = new JsonObject { ["note"] = "Un estilo más." } },
            ["replace"] = replace,
        });
        return duelist;
    }

    private static JsonNode Pack() => new JsonObject
    {
        ["formatVersion"] = 1,
        ["id"] = PackId,
        ["name"] = "Generated choices example",
        ["version"] = "1",
        ["classes"] = new JsonArray(Tinkerer(), Duelist("example-duelist", new JsonObject { ["policy"] = "everyLevel" }), Duelist("example-fencer", null)),
    };

    private async Task<CampaignScenario> ScenarioAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            if (!_imported)
            {
                var imported = await admin.PostAsync("/api/v1/admin/content-packs", new StringContent(Pack().ToJsonString(), Encoding.UTF8, "application/json"));
                Assert.True(imported.StatusCode == HttpStatusCode.Created, await imported.Content.ReadAsStringAsync());
                _imported = true;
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

    private static async Task<LevelUpChoiceDto> StyleAsync(CampaignScenario s, Guid id)
    {
        var plan = await PlanAsync(s, id);
        var style = Assert.Single(plan.Choices).Options.First(o => o.Eligible).Index;
        var response = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up", new { hitPointsRolled = 5, choices = new[] { new { key = "style", selected = new[] { style } } } });
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return Assert.Single(plan.Choices);
    }

    private static async Task<CharacterDetailDto> HeroAsync(CampaignScenario s, string classIndex, int level)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex, level } },
            baseAbilities = new { str = 10, dex = 12, con = 14, @int = 16, wis = 12, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(character.Id)).StatusCode);
        return await s.Player.GetCharacterAsync(character.Id);
    }

    private static async Task<LevelUpPlanDto> PlanAsync(CampaignScenario s, Guid id)
    {
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { id } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
        var response = await s.Player.Client.GetAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up");
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<LevelUpPlanDto>())!;
    }
}
