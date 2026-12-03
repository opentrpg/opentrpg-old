using System.Net;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class OptionChoiceFixedPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public sealed class OptionChoiceFixedPackTests(OptionChoiceFixedPackApiFactory factory) : IClassFixture<OptionChoiceFixedPackApiFactory>
{
    private const string PackId = "fijas-ejemplo";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static bool _imported;

    private static string I(string name) => $"{PackId}-{name}";

    private static JsonObject Pack() => new()
    {
        ["formatVersion"] = 1,
        ["id"] = PackId,
        ["name"] = "Fijas de ejemplo",
        ["version"] = "1",
        ["optionSets"] = new JsonArray(new JsonObject
        {
            ["setId"] = I("gremios"),
            ["name"] = "Gremios",
            ["options"] = new JsonArray(new JsonObject
            {
                ["index"] = I("gremio-faro"),
                ["name"] = "Gremio del faro",
                ["choices"] = new JsonArray(new JsonObject
                {
                    ["key"] = "oficio",
                    ["name"] = "Oficio",
                    ["kind"] = "Skill",
                    ["choose"] = 1,
                    ["from"] = new JsonArray("insight", "medicine"),
                    ["fixed"] = new JsonArray("nature"),
                    ["label"] = "Oficio del faro",
                }),
            }),
        }),
        ["classes"] = new JsonArray(new JsonObject
        {
            ["extends"] = "fighter",
            ["levelChoices"] = new JsonArray(
                new JsonObject { ["level"] = 2, ["key"] = "saber", ["name"] = "Saber", ["kind"] = "Skill", ["choose"] = 1, ["from"] = new JsonArray("history", "arcana", "religion"), ["replace"] = new JsonObject { ["policy"] = "everyLevel" } },
                new JsonObject { ["level"] = 2, ["key"] = "gremio", ["name"] = "Gremio", ["kind"] = "OptionSet", ["setId"] = I("gremios"), ["choose"] = 1 }),
        }),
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

    [Fact]
    public async Task An_option_choice_grants_its_fixed_part_and_shows_its_label()
    {
        var s = await ScenarioAsync();
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 1, new { str = 15, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 });
        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        var plan = await ContentPackCreationTests.PlanAsync(s.Player, hero.Id, "fighter");
        var trade = Assert.Single(plan.Choices, c => c.Key == $"{I("gremio-faro")}/oficio");
        Assert.Equal(("Oficio del faro", "nature", "Nature"), (trade.Label, Assert.Single(trade.Fixed).Index, trade.Fixed[0].Name));

        hero = await ContentPackCreationTests.ApplyAsync(s.Player, hero.Id, new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[]
            {
                new { key = "saber", selected = new[] { "history" } },
                new { key = "gremio", selected = new[] { I("gremio-faro") } },
                new { key = $"{I("gremio-faro")}/oficio", selected = new[] { "insight" } },
            },
        });
        Assert.Contains(hero.Proficiencies, p => p is { Type: "Skill", Key: "nature" });
        Assert.Contains(hero.Proficiencies, p => p is { Type: "Skill", Key: "insight" });
    }

    [Fact]
    public async Task Replacing_a_skill_pick_removes_the_old_proficiency()
    {
        var s = await ScenarioAsync();
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 1, new { str = 15, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 });
        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        hero = await ContentPackCreationTests.ApplyAsync(s.Player, hero.Id, new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[]
            {
                new { key = "saber", selected = new[] { "history" } },
                new { key = "gremio", selected = new[] { I("gremio-faro") } },
                new { key = $"{I("gremio-faro")}/oficio", selected = new[] { "medicine" } },
            },
        });
        Assert.Contains(hero.Proficiencies, p => p is { Type: "Skill", Key: "history" });

        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        hero = await ContentPackCreationTests.ApplyAsync(s.Player, hero.Id, new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[]
            {
                new { key = "subclass", selected = new[] { "champion" } },
                new { key = "saber", selected = new[] { "arcana" }, replaced = new[] { "history" } },
            },
        });
        Assert.Contains(hero.Proficiencies, p => p is { Type: "Skill", Key: "arcana" });
        Assert.DoesNotContain(hero.Proficiencies, p => p is { Type: "Skill", Key: "history" });
    }
}
