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
    [Theory]
    [InlineData("Lute")]
    [InlineData("Kit inventado")]
    [InlineData("THIEVES-TOOLS")]
    public async Task A_tool_choice_only_accepts_catalog_item_indexes(string value)
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed("artes-herramientas");
        pack["classes"]![0]!["levelChoices"]![1]!["from"] = new JsonArray("thieves-tools", value);

        var errors = await ImportErrorsAsync(admin, pack);

        var error = Assert.Single(errors, e => e.StartsWith("classes[0].levelChoices[1].from[1]:", StringComparison.Ordinal));
        Assert.Contains($"'{value}'", error, StringComparison.Ordinal);
        Assert.Contains("index", error, StringComparison.Ordinal);
    }

    [Theory]
    [InlineData("""{"resource":"ki","amount":0}""", "optionSets[0].options[0].cost.amount", null)]
    [InlineData("""{"resource":"ki","amount":21}""", "optionSets[0].options[0].cost.amount", null)]
    [InlineData("""{"amount":2}""", "optionSets[0].options[0].cost.resource", "Required")]
    [InlineData("""{"resource":"Ki Points","amount":2}""", "optionSets[0].options[0].cost.resource", "Invalid")]
    [InlineData("""{"resource":"recurso-inexistente","amount":2}""", "optionSets[0].options[0].cost.resource", "does not exist")]
    [InlineData("""{"resource":"rage","amount":1}""", "optionSets[0].options[0].cost.resource", "barbarian")]
    public async Task Invalid_costs_are_reported_with_their_path(string cost, string path, string? message)
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed("artes-malas");
        pack["optionSets"]![0]!["options"]![0]!["cost"] = JsonNode.Parse(cost);

        var errors = await ImportErrorsAsync(admin, pack);

        Assert.Contains(errors, e => e.StartsWith($"{path}:", StringComparison.Ordinal) && (message is null || e.Contains(message, StringComparison.Ordinal)));
    }

    [Theory]
    [InlineData("habilidad-inexistente", "There is no choice")]
    [InlineData("idioma-erudito", "after itself")]
    [InlineData("Habilidad Erudito", "Must be the key")]
    public async Task Invalid_after_is_reported(string after, string message)
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed("artes-orden");
        pack["classes"]![2]!["subclasses"]![0]!["levelChoices"]![0]!["after"] = after;

        var errors = await ImportErrorsAsync(admin, pack);

        Assert.Contains(errors, e => e.StartsWith("classes[2].subclasses[0].levelChoices[0].after:", StringComparison.Ordinal) && e.Contains(message, StringComparison.Ordinal));
    }

    [Fact]
    public async Task A_cycle_of_after_is_reported()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed("artes-ciclo");
        pack["classes"]![2]!["subclasses"]![0]!["levelChoices"]![2]!["after"] = "idioma-erudito";

        var errors = await ImportErrorsAsync(admin, pack);

        Assert.Contains(errors, e => e.Contains(".after:", StringComparison.Ordinal) && e.Contains("cycle", StringComparison.Ordinal));
    }
}
