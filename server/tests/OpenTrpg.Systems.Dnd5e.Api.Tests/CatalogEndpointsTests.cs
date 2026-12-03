using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

[Collection(CatalogCollection.Name)]
public partial class CatalogEndpointsTests(CatalogApiFactory factory)
{
    private const string Base = "/api/v1/systems/dnd5e/catalog";

    private async Task<HttpClient> ClientAsync() => (await factory.CreateSignedInUserAsync()).Client;

    private async Task<T> GetAsync<T>(string url)
    {
        var client = await ClientAsync();
        var response = await client.GetAsync(url);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }

    [Fact]
    public async Task Reference_tables_are_complete()
    {
        var conditions = await GetAsync<List<ConditionDto>>($"{Base}/conditions");
        Assert.Equal(16, conditions.Count);
        Assert.Contains(conditions, c => c.Index == "blinded" && c.Description.Count > 0);
        var concentration = Assert.Single(conditions, c => c.Index == "concentration");
        Assert.Equal("Concentration", concentration.Name);
        Assert.Contains(concentration.Description, d => d.Contains("Constitution saving throw", StringComparison.Ordinal));

        var tools = await GetAsync<List<ReferenceEntryDto>>($"{Base}/reference/tools");
        Assert.Equal(31, tools.Count);
        var thieves = Assert.Single(tools, t => t.Index == "thieves-tools");
        Assert.Contains("lock picks", Assert.Single(thieves.Description), StringComparison.Ordinal);
        Assert.All(tools, t => Assert.NotEmpty(t.Description));

        var skills = await GetAsync<List<SkillDto>>($"{Base}/skills");
        Assert.Equal(18, skills.Count);
        Assert.Contains(skills, s => s.Index == "acrobatics" && s.AbilityIndex == "dex");

        var background = Assert.Single(await GetAsync<List<BackgroundDto>>($"{Base}/backgrounds"));
        Assert.Equal("acolyte", background.Index);
        Assert.Equal("Shelter of the Faithful", background.FeatureName);
        var fixedSkills = Assert.Single(background.Choices!.Skills);
        Assert.Equal(("base", 0), (fixedSkills.Key, fixedSkills.Choose));
        Assert.Equal(["insight", "religion"], fixedSkills.Fixed.Select(f => f.Index));
        Assert.Equal(2, Assert.Single(background.Choices.Languages).Choose);
        Assert.Contains("15 gp", background.StartingEquipmentText);

        var rage = await GetAsync<FeatureDto>($"{Base}/features/rage");
        Assert.Equal(("Rage", "barbarian", 1), (rage.Name, rage.ClassIndex, rage.Level));
        Assert.NotEmpty(rage.Description);
    }

    private async Task<ItemDetailDto> FindItemAsync(string name)
    {
        var page = await GetAsync<PagedResult<ItemSummaryDto>>($"{Base}/items?search={Uri.EscapeDataString(name)}&pageSize=200");
        var summary = Assert.Single(page.Items, i => i.Name == name);
        return await GetAsync<ItemDetailDto>($"{Base}/items/{summary.Id}");
    }
}
