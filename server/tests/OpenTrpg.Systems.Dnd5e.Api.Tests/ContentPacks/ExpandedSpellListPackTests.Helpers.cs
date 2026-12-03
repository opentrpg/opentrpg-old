using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ExpandedSpellListPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string Patron = "pactos-ejemplo-hada";

    private const string PatronName = "Dama del Bosque de Ejemplo";

    private const string Domain = "pactos-ejemplo-dominio";

    private static JsonObject Pack() => JsonSerializer.SerializeToNode(new
    {
        formatVersion = 1,
        id = "pactos-ejemplo",
        name = "Pactos de Ejemplo",
        version = "1.0.0",
        classes = new object[]
        {
            new
            {
                extends = "warlock",
                subclasses = new[]
                {
                    new
                    {
                        index = Patron,
                        name = PatronName,
                        description = new[] { "Texto de ejemplo." },
                        expandedSpellList = new[] { new { index = "faerie-fire", level = 1 }, new { index = "sleep", level = 1 } },
                    },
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
                        name = "Dominio de Ejemplo",
                        description = new[] { "Texto de ejemplo." },
                        expandedSpellList = new[] { new { index = "magic-missile", level = 1 } },
                    },
                },
            },
        },
    })!.AsObject();

    private async Task ImportAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        var list = await admin.GetStringAsync(PacksUrl);
        if (list.Contains("pactos-ejemplo", StringComparison.Ordinal))
        {
            return;
        }

        var import = await admin.PostAsync(PacksUrl, Json(Pack()));
        Assert.True(import.StatusCode == HttpStatusCode.Created, await import.Content.ReadAsStringAsync());
    }

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task<List<string>> ImportErrorsAsync(HttpClient admin, JsonNode pack)
    {
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static async Task<CharacterDetailDto> LevelOneAsync(CampaignScenario s, string classIndex, string? subclass, string name)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, name);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex, subclassIndex = subclass, level = 1 } },
            baseAbilities = new { str = 8, dex = 14, con = 14, @int = 10, wis = 16, cha = 16 },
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

    private static async Task<SpellPreparationDto> PreparationAsync(SignedInUser actor, Guid id)
    {
        var response = await actor.Client.GetAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/spell-preparation");
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<SpellPreparationDto>())!;
    }
}
