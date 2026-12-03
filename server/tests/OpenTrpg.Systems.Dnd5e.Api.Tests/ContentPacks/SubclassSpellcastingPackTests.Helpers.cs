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

public partial class SubclassSpellcastingPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string Subclass = "runas-ejemplo-centinela";

    private const string SchoolsReason = "Only abjuration or evocation except at levels 3 and 8";

    private static readonly object SchoolFilter = new
    {
        spellList = "wizard",
        maxSpellLevelBySlots = true,
        schools = new[] { "abjuration", "evocation" },
        schoolsExceptAt = new[] { 8, 3 },
    };

    private static JsonObject Pack() => JsonSerializer.SerializeToNode(new
    {
        formatVersion = 1,
        id = "runas-ejemplo",
        name = "Runas de Ejemplo",
        version = "1.0.0",
        classes = new[]
        {
            new
            {
                extends = "fighter",
                subclasses = new[]
                {
                    new
                    {
                        index = Subclass,
                        name = "Centinela rúnico de ejemplo",
                        description = new[] { "Texto de ejemplo." },
                        spellcasting = new
                        {
                            progression = "third",
                            ability = "int",
                            fromLevel = 3,
                            spellList = "wizard",
                            cantripsKnown = new Dictionary<string, int> { ["3"] = 2, ["10"] = 3 },
                            spellsKnown = new Dictionary<string, int> { ["3"] = 3, ["4"] = 4, ["7"] = 5 },
                        },
                        levelChoices = new object[]
                        {
                            new { level = 3, key = "trucos", name = "Trucos rúnicos", kind = "CantripsKnown", filter = new { spellList = "wizard" } },
                            new { level = 3, key = "conjuros", name = "Conjuros rúnicos", kind = "SpellsKnown", filter = SchoolFilter },
                            new { level = 4, key = "conjuros", name = "Conjuros rúnicos", kind = "SpellsKnown", filter = SchoolFilter },
                        },
                    },
                },
            },
        },
    })!.AsObject();

    private async Task ImportAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        var list = await admin.GetStringAsync(PacksUrl);
        if (list.Contains("runas-ejemplo", StringComparison.Ordinal))
        {
            return;
        }

        var import = await admin.PostAsync(PacksUrl, Json(Pack()));
        Assert.True(import.StatusCode == HttpStatusCode.Created, await import.Content.ReadAsStringAsync());
    }

    private static int MaxSlots(CharacterDetailDto detail, int level) => detail.SpellSlots.FirstOrDefault(s => s.Level == level)?.Max ?? 0;

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task<List<string>> ImportErrorsAsync(HttpClient admin, JsonNode pack)
    {
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static async Task<CharacterDetailDto> PatchAsync(CampaignScenario s, Guid id, (string Class, string? Subclass, int Level)[] classes, bool player = false)
    {
        var client = player ? s.Player.Client : s.Dm.Client;
        var patch = await client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new
        {
            classes = classes.Select(c => new { classIndex = c.Class, subclassIndex = c.Subclass, level = c.Level }).ToArray(),
            baseAbilities = new { str = 16, dex = 12, con = 14, @int = 14, wis = 10, cha = 8 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static async Task GrantAsync(CampaignScenario s, Guid characterId)
    {
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { characterId } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
    }

    private static async Task<LevelUpPlanDto> PlanAsync(SignedInUser actor, Guid id)
    {
        var response = await actor.Client.GetAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up");
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<LevelUpPlanDto>())!;
    }
}
