using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class ReplacePolicyPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class ReplacePolicyPackTests(ReplacePolicyPackApiFactory factory) : IClassFixture<ReplacePolicyPackApiFactory>
{
    private const string PackId = "politica-ejemplo";

    private const string PacksUrl = "/api/v1/admin/content-packs";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static bool _imported;

    private static string I(string name) => $"{PackId}-{name}";

    private static JsonObject Choice(int level, string key, JsonObject? replace, int choose = 1) => new()
    {
        ["level"] = level,
        ["key"] = key,
        ["name"] = "Señas",
        ["kind"] = "OptionSet",
        ["setId"] = I("senas"),
        ["choose"] = choose,
        ["replace"] = replace,
    };

    private static JsonObject Pack(params JsonObject[] levelChoices) => new()
    {
        ["formatVersion"] = 1,
        ["id"] = PackId,
        ["name"] = "Política de ejemplo",
        ["version"] = "1",
        ["optionSets"] = new JsonArray(new JsonObject
        {
            ["setId"] = I("senas"),
            ["name"] = "Señas",
            ["options"] = new JsonArray(
                new[] { "a", "b", "c", "d", "e", "f", "g" }.Select(n => (JsonNode)new JsonObject { ["index"] = I($"sena-{n}"), ["name"] = $"Seña {n.ToUpperInvariant()}" }).ToArray()),
        }),
        ["classes"] = new JsonArray(new JsonObject { ["extends"] = "fighter", ["levelChoices"] = new JsonArray(levelChoices) }),
    };

    private static JsonObject ValidPack() => Pack(
        Choice(2, "senas-nivel", new JsonObject { ["policy"] = "atLevels", ["levels"] = new JsonArray(4) }),
        Choice(2, "senas-nuevas", new JsonObject { ["policy"] = "whenGainingNew" }),
        Choice(4, "senas-nuevas", new JsonObject { ["policy"] = "whenGainingNew" }),
        Choice(2, "senas-descanso", new JsonObject { ["policy"] = "onRest", ["rest"] = "short", ["count"] = 2 }, choose: 2));

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private async Task<(CampaignScenario Scenario, CharacterDetailDto Hero)> LevelTwoAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            if (!_imported)
            {
                var imported = await admin.PostAsync(PacksUrl, Json(ValidPack()));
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
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 1, new { str = 15, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 });
        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        hero = await ContentPackCreationTests.ApplyAsync(s.Player, hero.Id, new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[]
            {
                new { key = "senas-nivel", selected = new[] { I("sena-a") } },
                new { key = "senas-nuevas", selected = new[] { I("sena-b") } },
                new { key = "senas-descanso", selected = new[] { I("sena-c"), I("sena-e") } },
            },
        });
        return (s, hero);
    }

    private static async Task<RestReplacementsDto> RestReplacementsAsync(SignedInUser actor, Guid id, string kind)
    {
        var response = await actor.Client.GetAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/rest-replacements?kind={kind}");
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<RestReplacementsDto>())!;
    }
}
