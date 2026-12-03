using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using System.Net;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ReplacePolicyPackTests
{
    [Fact]
    public async Task Each_policy_allows_replacing_only_at_its_level_ups()
    {
        var (s, hero) = await LevelTwoAsync();
        Assert.Equal(2, hero.Sheet.TotalLevel);

        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        var third = await ContentPackCreationTests.PlanAsync(s.Player, hero.Id, "fighter");
        Assert.DoesNotContain(third.Choices, c => c.Key is "senas-nivel" or "senas-nuevas" or "senas-descanso");
        hero = await ContentPackCreationTests.ApplyAsync(s.Player, hero.Id, new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[] { new { key = "subclass", selected = new[] { "champion" } } },
        });

        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        var fourth = await ContentPackCreationTests.PlanAsync(s.Player, hero.Id, "fighter");
        var atLevels = Assert.Single(fourth.Choices, c => c.Key == "senas-nivel");
        Assert.Equal((0, "atLevels", 4, 1), (atLevels.Choose, atLevels.Replace?.Policy, Assert.Single(atLevels.Replace!.Levels!), atLevels.Replace.Count));
        Assert.Equal(I("sena-a"), Assert.Single(atLevels.Known).Index);
        var gaining = Assert.Single(fourth.Choices, c => c.Key == "senas-nuevas");
        Assert.Equal((1, "whenGainingNew", I("sena-b")), (gaining.Choose, gaining.Replace?.Policy, Assert.Single(gaining.Known).Index));
        Assert.DoesNotContain(fourth.Choices, c => c.Key == "senas-descanso");
    }

    [Fact]
    public async Task The_replace_rule_is_validated_and_the_old_flag_is_gone()
    {
        var admin = await factory.CreateAdminClientAsync();
        var bad = Pack(
            Choice(2, "uno", new JsonObject { ["policy"] = "siempre" }),
            Choice(2, "dos", new JsonObject { ["policy"] = "atLevels" }),
            Choice(2, "tres", new JsonObject { ["policy"] = "everyLevel", ["levels"] = new JsonArray(5), ["rest"] = "long" }),
            Choice(2, "cuatro", new JsonObject { ["policy"] = "onRest", ["rest"] = "medium" }),
            Choice(2, "cinco", new JsonObject { ["policy"] = "atLevels", ["levels"] = new JsonArray(21) }),
            Choice(2, "seis", new JsonObject { ["policy"] = "everyLevel", ["count"] = 6 }));
        bad["id"] = "politica-mala";
        var errors = await ErrorsAsync(admin, bad);
        Assert.Contains(errors, e => e.StartsWith("classes[0].levelChoices[0].replace.policy:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[0].levelChoices[1].replace.levels:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[0].levelChoices[2].replace.levels:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[0].levelChoices[2].replace.rest:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[0].levelChoices[3].replace.rest:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[0].levelChoices[4].replace.levels[0]:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[0].levelChoices[5].replace.count:", StringComparison.Ordinal));

        var old = Pack(Choice(2, "viejo", null));
        old["id"] = "politica-vieja";
        old["classes"]![0]!["levelChoices"]![0]!["replaces"] = true;
        Assert.Contains(await ErrorsAsync(admin, old), e => e.Contains("replaces", StringComparison.Ordinal));
    }

    private static async Task<List<string>> ErrorsAsync(HttpClient admin, JsonNode pack)
    {
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }
}
