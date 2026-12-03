using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Items;

namespace OpenTrpg.Core.Api.Tests.Items;

[Collection(CatalogCollection.Name)]
public partial class InventoryEndpointsTests(CatalogApiFactory factory)
{
    private static readonly object MagicRing = new { name = "Anillo", category = "MagicItem", system = new { requiresAttunement = true } };

    [Fact]
    public async Task Owner_of_a_draft_adds_items_directly()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var swordId = await s.Player.SrdItemIdAsync("Longsword");

        var response = await s.Player.Client.PostAsJsonAsync(ItemTestHelpers.InventoryUrl(character.Id), new { templateId = swordId, quantity = 1 });

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var item = (await response.Content.ReadFromJsonAsync<CharacterItemDto>())!;
        Assert.Equal((swordId, "Longsword", 1, false), (item.TemplateId, item.TemplateName, item.Quantity, item.IsCustom));
        Assert.Equal("longsword", item.TemplateIndex);
        Assert.Equal(("Longsword", "Weapon", "1d8", "1d10"), (item.Effective.Name, item.Effective.Category, item.Effective.Damage!.Dice, item.Effective.Damage!.Versatile));
        var inventory = await s.Player.GetInventoryAsync(character.Id);
        Assert.Equal(item.Id, Assert.Single(inventory.Items).Id);
        Assert.Equal(3m, inventory.TotalWeightLb);
        Assert.Equal(150, inventory.CarryCapacityLb);
        var detail = await s.Player.GetCharacterAsync(character.Id);
        Assert.Equal(item.Id, Assert.Single(detail.Inventory.Items).Id);
    }

    [Fact]
    public async Task Overrides_only_include_the_defined_fields()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var swordId = await s.Player.SrdItemIdAsync("Longsword");

        var response = await s.Player.Client.PostAsJsonAsync(ItemTestHelpers.InventoryUrl(character.Id), new
        {
            templateId = swordId,
            quantity = 1,
            overrides = new { name = "Longsword +1", system = new { attackBonus = 1, damageBonus = 1, effects = new[] { "+1 a ataque y daño" } } },
        });

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        using var json = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        var overrides = json.RootElement.GetProperty("overrides");
        Assert.Equal(["name", "system"], overrides.EnumerateObject().Select(p => p.Name));
        Assert.Equal(["attackBonus", "damageBonus", "effects"], overrides.GetProperty("system").EnumerateObject().Select(p => p.Name));
        Assert.True(json.RootElement.GetProperty("isCustom").GetBoolean());
        Assert.Equal(1, json.RootElement.GetProperty("effective").GetProperty("system").GetProperty("attackBonus").GetInt32());
        Assert.Equal("1d8", json.RootElement.GetProperty("effective").GetProperty("system").GetProperty("damage").GetProperty("dice").GetString());
    }

    [Fact]
    public async Task Custom_item_without_template_needs_a_name()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);

        var response = await s.Player.Client.PostAsJsonAsync(ItemTestHelpers.InventoryUrl(character.Id), new { quantity = 1, overrides = new { category = "Other" } });
        var unknown = await s.Player.Client.PostAsJsonAsync(ItemTestHelpers.InventoryUrl(character.Id), new { templateId = Guid.NewGuid(), quantity = 1 });

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, unknown.StatusCode);
        Assert.True((await unknown.ReadProblemAsync()).HasFieldError("templateId"));
    }

    [Fact]
    public async Task Active_player_adding_an_item_creates_an_AddItem_request_that_the_dm_approves()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        var ropeId = await s.Player.SrdItemIdAsync("Rope, hempen (50 feet)");

        var response = await s.Player.Client.PostAsJsonAsync(ItemTestHelpers.InventoryUrl(character.Id), new { templateId = ropeId, quantity = 2 });

        Assert.Equal(HttpStatusCode.Accepted, response.StatusCode);
        var request = (await response.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
        Assert.Equal(("AddItem", "Pending"), (request.Type, request.Status));
        Assert.Equal("Rope, hempen (50 feet)", request.Before!.Value.GetProperty("template").GetProperty("name").GetString());
        Assert.Empty((await s.Player.GetInventoryAsync(character.Id)).Items);

        var approved = await s.Dm.ApproveAsync(request.Id);

        Assert.Equal("Approved", approved.Status);
        var item = Assert.Single((await s.Player.GetInventoryAsync(character.Id)).Items);
        Assert.Equal((ropeId, 2), (item.TemplateId, item.Quantity));
    }

    [Fact]
    public async Task Active_player_custom_item_creates_a_CustomItem_request()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);

        var response = await s.Player.Client.PostAsJsonAsync(ItemTestHelpers.InventoryUrl(character.Id), new { quantity = 1, overrides = new { name = "Medallón de la abuela" } });

        Assert.Equal(HttpStatusCode.Accepted, response.StatusCode);
        var request = (await response.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
        Assert.Equal("CustomItem", request.Type);
        Assert.Null(request.Before);
        await s.Dm.ApproveAsync(request.Id);
        var item = Assert.Single((await s.Player.GetInventoryAsync(character.Id)).Items);
        Assert.Equal(("Medallón de la abuela", true, (Guid?)null), (item.Effective.Name, item.IsCustom, item.TemplateId));
        Assert.Null(item.TemplateIndex);
    }

    [Fact]
    public async Task Dm_adds_items_directly_to_active_characters()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);

        await s.Dm.AddItemAsync(character.Id, new { quantity = 1, overrides = new { name = "Llave de la cripta" } });

        Assert.Single((await s.Player.GetInventoryAsync(character.Id)).Items);
    }

    [Fact]
    public async Task Other_players_cannot_see_or_change_the_inventory()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var other = await factory.CreateSignedInUserAsync("Other Player");
        await s.Owner.AddMemberAsync(s.CampaignId, other, CampaignScenario.PlayerRole);
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var item = await s.Player.AddItemAsync(character.Id, new { quantity = 1, overrides = new { name = "Diario" } });

        Assert.Equal(HttpStatusCode.Forbidden, (await other.Client.GetAsync(ItemTestHelpers.InventoryUrl(character.Id))).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await other.PatchItemAsync(character.Id, item.Id, new { notes = "mío" })).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await other.Client.PostAsJsonAsync(ItemTestHelpers.InventoryUrl(character.Id), new { quantity = 1, overrides = new { name = "x" } })).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Outsider.Client.GetAsync(ItemTestHelpers.InventoryUrl(character.Id))).StatusCode);
    }
}
