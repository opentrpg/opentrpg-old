using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Users;
using OpenTrpg.Core.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests;

public class GameSystemEndpointsTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    private const string AttributionJson =
        """{"ruleset":"srd-5.1","license":"CC-BY-4.0","text":"This work includes material taken from the System Reference Document 5.1 (“SRD 5.1”) by Wizards of the Coast LLC and available at https://dnd.wizards.com/resources/systems-reference-document. The SRD 5.1 is licensed under the Creative Commons Attribution 4.0 International License available at https://creativecommons.org/licenses/by/4.0/legalcode."}""";

    [Fact]
    public async Task Systems_require_authentication()
    {
        var response = await factory.CreateClient().GetAsync("/api/v1/systems");

        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task Systems_list_the_single_default_system()
    {
        var user = await factory.CreateSignedInUserAsync();

        var response = await user.Client.GetAsync("/api/v1/systems");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var system = Assert.Single((await response.Content.ReadFromJsonAsync<List<GameSystemDto>>())!);
        Assert.Equal(("dnd5e", "Dungeons & Dragons 5e (SRD 5.1)", "5.1", true), (system.Id, system.Name, system.Version, system.IsDefault));
        Assert.Contains("\"isDefault\":true", await response.Content.ReadAsStringAsync());
    }

    [Theory]
    [InlineData("en", "Weapon", "Very rare", "Magic items")]
    [InlineData("es", "Arma", "Muy rara", "Objetos mágicos")]
    public async Task Systems_describe_their_item_categories_and_filters_in_the_request_language(string language, string weapon, string veryRare, string magic)
    {
        var user = await factory.CreateSignedInUserAsync();
        using var request = new HttpRequestMessage(HttpMethod.Get, "/api/v1/systems");
        request.Headers.TryAddWithoutValidation("Accept-Language", language);

        var items = Assert.Single((await (await user.Client.SendAsync(request)).Content.ReadFromJsonAsync<List<GameSystemDto>>())!).Items;

        Assert.Equal(
            ["Weapon", "Armor", "Shield", "AdventuringGear", "Tool", "Mount", "Consumable", "MagicItem", "Other"],
            items.Categories.Select(c => c.Key));
        Assert.Equal(weapon, items.Categories[0].Label);
        Assert.Equal(["rarity", "magic"], items.Filters.Select(f => f.Key));
        Assert.Equal(["Common", "Uncommon", "Rare", "VeryRare", "Legendary", "Artifact", "Varies"], items.Filters[0].Values.Select(v => v.Key));
        Assert.Equal(veryRare, items.Filters[0].Values[3].Label);
        Assert.Equal(("true", magic), (items.Filters[1].Values[0].Key, items.Filters[1].Values[0].Label));
    }

    [Theory]
    [InlineData("en", "Attack range", "Melee")]
    [InlineData("es", "Alcance del ataque", "Cuerpo a cuerpo")]
    public async Task Systems_publish_their_condition_vocabulary(string language, string label, string melee)
    {
        var user = await factory.CreateSignedInUserAsync();
        using var request = new HttpRequestMessage(HttpMethod.Get, "/api/v1/systems");
        request.Headers.TryAddWithoutValidation("Accept-Language", language);

        var conditions = Assert.Single((await (await user.Client.SendAsync(request)).Content.ReadFromJsonAsync<List<GameSystemDto>>())!).Conditions;

        var range = Assert.Single(conditions, c => c.Key == "attackRange");
        Assert.Equal((label, "Attack", "Melee", melee), (range.Label, range.Context, range.Values![0].Key, range.Values[0].Label));
        Assert.Equal(("Sheet", null), conditions.Single(c => c.Key == "state") is var state ? (state.Context, state.Values) : default);
        Assert.Contains(conditions, c => c is { Key: "armor", Context: "Sheet" } && c.Values!.Any(v => v.Key == "None"));
    }

    [Fact]
    public async Task Attribution_is_byte_identical_to_the_previous_response()
    {
        var user = await factory.CreateSignedInUserAsync();

        var response = await user.Client.GetAsync("/api/v1/systems/dnd5e/catalog/attribution");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(AttributionJson, await response.Content.ReadAsStringAsync());
    }

    [Fact]
    public async Task Campaign_without_system_uses_dnd5e()
    {
        var owner = await factory.CreateSignedInUserAsync();

        var response = await owner.Client.PostAsJsonAsync("/api/v1/campaigns", new { name = "Sin sistema" });

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var campaign = (await response.Content.ReadFromJsonAsync<CampaignDto>())!;
        Assert.Equal("dnd5e", campaign.SystemId);
        Assert.Equal("dnd5e", (await owner.Client.GetFromJsonAsync<CampaignDto>($"/api/v1/campaigns/{campaign.Id}"))!.SystemId);
        var summary = Assert.Single((await owner.Client.GetFromJsonAsync<List<CampaignSummaryDto>>("/api/v1/campaigns"))!);
        Assert.Equal("dnd5e", summary.SystemId);
    }

    [Theory]
    [InlineData("dnd5e")]
    [InlineData(" DND5E ")]
    public async Task Campaign_with_dnd5e_uses_dnd5e(string systemId)
    {
        var owner = await factory.CreateSignedInUserAsync();

        var response = await owner.Client.PostAsJsonAsync("/api/v1/campaigns", new { name = "Con sistema", systemId });

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        Assert.Equal("dnd5e", (await response.Content.ReadFromJsonAsync<CampaignDto>())!.SystemId);
    }

    [Fact]
    public async Task Campaign_with_an_unknown_system_is_rejected()
    {
        var owner = await factory.CreateSignedInUserAsync();

        var response = await owner.Client.PostAsJsonAsync("/api/v1/campaigns", new { name = "GURPS", systemId = "gurps" });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = await response.ReadProblemAsync();
        Assert.Equal("unknown-system", problem.GetProperty("code").GetString());
        Assert.True(problem.HasFieldError("systemId"));
        Assert.Contains("Unknown game system: «gurps».", problem.ToString());
        Assert.Empty((await owner.Client.GetFromJsonAsync<List<CampaignSummaryDto>>("/api/v1/campaigns"))!);
    }

    [Fact]
    public async Task Campaign_with_a_too_long_system_is_rejected()
    {
        var owner = await factory.CreateSignedInUserAsync();

        var response = await owner.Client.PostAsJsonAsync(
            "/api/v1/campaigns", new { name = "Largo", systemId = new string('x', Campaign.SystemIdMaxLength + 1) });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.True((await response.ReadProblemAsync()).HasFieldError("systemId"));
    }
}
