using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Items;

namespace OpenTrpg.Core.Api.Tests.Items;

public partial class InventoryEndpointsTests
{
    [Fact]
    public async Task Patch_sets_notes_order_and_charges_without_approval()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        var wand = await s.Dm.AddItemAsync(character.Id, new { quantity = 1, overrides = new { name = "Varita de proyectiles", category = "MagicItem" } });

        var response = await s.Player.PatchItemAsync(character.Id, wand.Id, new { notes = "Recarga al amanecer", sortOrder = 5, charges = 7 });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var updated = (await response.Content.ReadFromJsonAsync<CharacterItemDto>())!;
        Assert.Equal(("Recarga al amanecer", 5, 7, 7), (updated.Notes, updated.SortOrder, updated.Charges, updated.ChargesMax));

        var used = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.InventoryUrl(character.Id)}/{wand.Id}/use", new { amount = 2 });
        Assert.Equal(HttpStatusCode.OK, used.StatusCode);
        Assert.Equal(5, Assert.Single((await used.Content.ReadFromJsonAsync<InventoryDto>())!.Items).Charges);

        var cleared = await s.Player.PatchItemAsync(character.Id, wand.Id, new { notes = (string?)null });
        Assert.Null((await cleared.Content.ReadFromJsonAsync<CharacterItemDto>())!.Notes);
    }

    [Fact]
    public async Task Using_a_consumable_subtracts_and_removes_it_at_zero()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var potion = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Potion of Healing"), quantity = 2 });
        var sword = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Longsword"), quantity = 1 });

        var first = await s.Player.Client.PostAsync($"{ItemTestHelpers.InventoryUrl(character.Id)}/{potion.Id}/use", null);
        Assert.Equal(1, (await first.Content.ReadFromJsonAsync<InventoryDto>())!.Items.Single(i => i.Id == potion.Id).Quantity);
        var second = await s.Player.Client.PostAsync($"{ItemTestHelpers.InventoryUrl(character.Id)}/{potion.Id}/use", null);
        Assert.DoesNotContain((await second.Content.ReadFromJsonAsync<InventoryDto>())!.Items, i => i.Id == potion.Id);
        var useSword = await s.Player.Client.PostAsync($"{ItemTestHelpers.InventoryUrl(character.Id)}/{sword.Id}/use", null);
        Assert.Equal(HttpStatusCode.BadRequest, useSword.StatusCode);
    }

    [Fact]
    public async Task Removing_items_is_direct_in_draft_and_needs_approval_when_active()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var draft = await s.Player.CreateCharacterAsync(s.CampaignId, "Borrador");
        var draftItem = await s.Player.AddItemAsync(draft.Id, new { templateId = await s.Player.SrdItemIdAsync("Arrow"), quantity = 20 });
        var active = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);
        var activeItem = await s.Dm.AddItemAsync(active.Id, new { quantity = 3, overrides = new { name = "Gema" } });

        var partial = await s.Player.Client.SendAsync(new HttpRequestMessage(HttpMethod.Delete, $"{ItemTestHelpers.InventoryUrl(draft.Id)}/{draftItem.Id}")
        {
            Content = JsonContent.Create(new { quantity = 5 }),
        });
        Assert.Equal(HttpStatusCode.NoContent, partial.StatusCode);
        Assert.Equal(15, Assert.Single((await s.Player.GetInventoryAsync(draft.Id)).Items).Quantity);
        Assert.Equal(HttpStatusCode.NoContent, (await s.Player.Client.DeleteAsync($"{ItemTestHelpers.InventoryUrl(draft.Id)}/{draftItem.Id}")).StatusCode);
        Assert.Empty((await s.Player.GetInventoryAsync(draft.Id)).Items);

        var pending = await s.Player.Client.DeleteAsync($"{ItemTestHelpers.InventoryUrl(active.Id)}/{activeItem.Id}");
        Assert.Equal(HttpStatusCode.Accepted, pending.StatusCode);
        var request = (await pending.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
        Assert.Equal("RemoveItem", request.Type);
        Assert.Equal("Gema", request.Payload.GetProperty("itemName").GetString());
        Assert.Equal(3, request.Before!.Value.GetProperty("quantity").GetInt32());
        Assert.Single((await s.Player.GetInventoryAsync(active.Id)).Items);

        await s.Dm.ApproveAsync(request.Id);
        Assert.Empty((await s.Player.GetInventoryAsync(active.Id)).Items);
    }

    [Fact]
    public async Task Money_is_direct_for_the_dm_and_needs_approval_for_an_active_owner()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var draft = await s.Player.CreateCharacterAsync(s.CampaignId, "Borrador");
        var active = await s.Player.CreateActiveCharacterAsync(s.Dm, s.CampaignId);

        var draftMoney = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(draft.Id)}/money", new { deltaCp = 1500, reason = "Equipo inicial" });
        Assert.Equal(HttpStatusCode.OK, draftMoney.StatusCode);
        Assert.Equal(1500, (await draftMoney.Content.ReadFromJsonAsync<InventoryDto>())!.CopperPieces);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(draft.Id)}/money", new { deltaCp = -1501, reason = "x" })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(draft.Id)}/money", new { deltaCp = 0 })).StatusCode);

        await s.Dm.GiveMoneyAsync(active.Id, 100);
        var pending = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.CharacterUrl(active.Id)}/money", new { deltaCp = 250, reason = "Botín" });
        Assert.Equal(HttpStatusCode.Accepted, pending.StatusCode);
        var request = (await pending.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
        Assert.Equal(("AdjustMoney", 250), (request.Type, request.Payload.GetProperty("deltaCp").GetInt32()));
        Assert.Equal(100, request.Before!.Value.GetProperty("copperPieces").GetInt32());
        Assert.Equal(100, (await s.Player.GetInventoryAsync(active.Id)).CopperPieces);

        await s.Dm.ApproveAsync(request.Id);
        Assert.Equal(350, (await s.Player.GetInventoryAsync(active.Id)).CopperPieces);
    }
}
