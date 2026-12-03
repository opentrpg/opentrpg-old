using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Items;

public partial class ItemModifierEndpointsTests
{
    [Fact]
    public async Task Overrides_distinguish_absent_modifiers_from_an_empty_list()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var template = await s.Dm.CreateHomebrewAsync(s.CampaignId, AgileGloves);

        var kept = await s.Player.AddItemAsync(character.Id, new { templateId = template.Id, quantity = 1, overrides = new { name = "Guantes" } });
        var removed = await s.Player.Client.PostAsJsonAsync(ItemTestHelpers.InventoryUrl(character.Id), new
        {
            templateId = template.Id,
            quantity = 1,
            overrides = new { system = new { modifiers = Array.Empty<object>() } },
        });

        Assert.Null(kept.Overrides.Modifiers);
        Assert.Single(kept.Effective.Modifiers);
        Assert.Equal(HttpStatusCode.Created, removed.StatusCode);
        using var json = JsonDocument.Parse(await removed.Content.ReadAsStringAsync());
        Assert.Equal(0, json.RootElement.GetProperty("overrides").GetProperty("system").GetProperty("modifiers").GetArrayLength());
        Assert.Equal(0, json.RootElement.GetProperty("effective").GetProperty("system").GetProperty("modifiers").GetArrayLength());
        Assert.True(json.RootElement.GetProperty("isCustom").GetBoolean());
        var inventory = await s.Player.GetInventoryAsync(character.Id);
        Assert.Equal(2, inventory.Items.Count);
        Assert.Contains(inventory.Items, i => i.Overrides.Modifiers is { Count: 0 });
    }

    [Fact]
    public async Task Patching_a_homebrew_replaces_its_modifiers()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var item = await s.Dm.CreateHomebrewAsync(s.CampaignId, AgileGloves);
        var url = $"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{item.Id}";

        var replaced = await s.Dm.Client.PatchAsJsonAsync(url, new { system = new { modifiers = new[] { new { kind = "SpeedBonus", value = 10 } } } });
        Assert.Equal(HttpStatusCode.OK, replaced.StatusCode);
        Assert.Equal("SpeedBonus", Assert.Single((await replaced.Content.ReadFromJsonAsync<ItemDetailDto>())!.Modifiers).Kind);

        var name = await s.Dm.Client.PatchAsJsonAsync(url, new { name = "Botas" });
        Assert.Single((await name.Content.ReadFromJsonAsync<ItemDetailDto>())!.Modifiers);

        var cleared = await s.Dm.Client.PatchAsJsonAsync(url, new { system = new { modifiers = (object?)null } });
        Assert.Empty((await cleared.Content.ReadFromJsonAsync<ItemDetailDto>())!.Modifiers);
    }

    [Theory]
    [InlineData("{\"kind\":\"AbilityBonus\",\"value\":2}")]
    [InlineData("{\"kind\":\"AbilityBonus\",\"target\":\"luck\",\"value\":2}")]
    [InlineData("{\"kind\":\"Flying\",\"value\":2}")]
    [InlineData("{\"kind\":\"ArmorClassBonus\",\"value\":31}")]
    [InlineData("{\"kind\":\"ArmorClassBonus\",\"target\":\"dex\",\"value\":1}")]
    [InlineData("{\"kind\":\"AbilitySet\",\"target\":\"str\",\"value\":0}")]
    public async Task Invalid_modifiers_return_400(string modifier)
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var body = $"{{\"name\":\"Objeto\",\"category\":\"MagicItem\",\"system\":{{\"modifiers\":[{modifier}]}}}}";

        var homebrew = await s.Dm.Client.PostAsync(ItemTestHelpers.ItemsUrl(s.CampaignId), new StringContent(body, System.Text.Encoding.UTF8, "application/json"));
        var custom = await s.Player.Client.PostAsync(
            ItemTestHelpers.InventoryUrl(character.Id),
            new StringContent($"{{\"quantity\":1,\"overrides\":{body}}}", System.Text.Encoding.UTF8, "application/json"));

        Assert.Equal(HttpStatusCode.BadRequest, homebrew.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, custom.StatusCode);
    }

    [Fact]
    public async Task Too_many_modifiers_return_400()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var modifiers = Enumerable.Repeat(new { kind = "SpeedBonus", value = 5 }, 11).ToArray();

        var response = await s.Dm.Client.PostAsJsonAsync(ItemTestHelpers.ItemsUrl(s.CampaignId), new { name = "Botas", category = "MagicItem", system = new { modifiers } });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }
}
