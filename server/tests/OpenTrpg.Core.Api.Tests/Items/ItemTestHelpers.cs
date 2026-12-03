using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;

namespace OpenTrpg.Core.Api.Tests.Items;

internal static partial class ItemTestHelpers
{
    public static string CharacterUrl(Guid id) => $"/api/v1/characters/{id}";

    public static string Dnd5eCharacterUrl(Guid id) => $"/api/v1/systems/dnd5e/characters/{id}";

    public static string InventoryUrl(Guid characterId) => $"{CharacterUrl(characterId)}/inventory";

    public static string ItemsUrl(Guid campaignId) => $"/api/v1/campaigns/{campaignId}/items";

    public static string ShopUrl(Guid shopId) => $"/api/v1/shops/{shopId}";

    public static async Task<Guid> SrdItemIdAsync(this SignedInUser actor, string name)
    {
        var response = await actor.Client.GetAsync($"/api/v1/systems/dnd5e/catalog/items?search={Uri.EscapeDataString(name)}&pageSize=50");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var page = (await response.Content.ReadFromJsonAsync<PagedResult<ItemSummaryDto>>())!;
        return page.Items.First(i => i.Name == name).Id;
    }

    public static async Task<CharacterDetailDto> CreateCharacterAsync(this SignedInUser actor, Guid campaignId, string name = "Héroe")
    {
        var response = await actor.Client.PostAsJsonAsync($"/api/v1/campaigns/{campaignId}/characters", new { name });
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    public static async Task AnswerClassChoicesAsync(this HttpClient client, Guid characterId)
    {
        var url = $"{Dnd5eCharacterUrl(characterId)}/origin-choices";
        var plan = JsonNode.Parse(await client.GetStringAsync(url))!;
        var choices = plan["choices"]!.AsArray().Select(c => c!.AsObject())
            .Where(c => c["key"]!.GetValue<string>().StartsWith("class.", StringComparison.Ordinal) && c["required"]!.GetValue<int>() > 0)
            .ToList();
        if (choices.Count == 0)
        {
            return;
        }

        var picked = new Dictionary<string, List<string>>(StringComparer.Ordinal);
        bool Met(JsonNode? requires) => requires is null
            || (picked.TryGetValue(requires["choiceKey"]!.GetValue<string>(), out var parent) && parent.Contains(requires["index"]!.GetValue<string>()));

        bool progress;
        do
        {
            progress = false;
            foreach (var choice in choices.Where(c => !picked.ContainsKey(c["key"]!.GetValue<string>()) && Met(c["requires"])).ToList())
            {
                var key = choice["key"]!.GetValue<string>();
                var required = choice["required"]!.GetValue<int>();
                picked[key] = choice["freeText"]!.GetValue<bool>()
                    ? Enumerable.Range(1, required).Select(n => $"Valor {n}").ToList()
                    : choice["options"]!.AsArray()
                        .Where(o => o!["eligible"]!.GetValue<bool>() && Met(o["requires"]))
                        .OrderBy(o => o!["effectsPreview"]?.AsArray().Count ?? 0)
                        .Take(required)
                        .Select(o => o!["index"]!.GetValue<string>())
                        .ToList();
                progress = true;
            }
        }
        while (progress);

        var saved = await client.PutAsJsonAsync(url, new { choices = picked.Select(p => new { key = p.Key, selected = p.Value }) });
        Assert.True(saved.StatusCode == HttpStatusCode.OK, await saved.Content.ReadAsStringAsync());
    }

    public static async Task<HttpResponseMessage> ActivateAsync(this SignedInUser dm, Guid characterId)
    {
        await dm.Client.AnswerClassChoicesAsync(characterId);
        return await dm.Client.PostAsync($"{CharacterUrl(characterId)}/activate", null);
    }

    public static async Task<CharacterDetailDto> CreateActiveCharacterAsync(this SignedInUser owner, SignedInUser dm, Guid campaignId, string name = "Activo")
    {
        var character = await owner.CreateCharacterAsync(campaignId, name);
        var response = await dm.Client.PostAsync($"{CharacterUrl(character.Id)}/activate", null);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    public static async Task<InventoryDto> GiveMoneyAsync(this SignedInUser dm, Guid characterId, int deltaCp)
    {
        var response = await dm.Client.PostAsJsonAsync($"{CharacterUrl(characterId)}/money", new { delta = deltaCp, reason = "Prueba" });
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<InventoryDto>())!;
    }

    public static async Task<CharacterItemDto> AddItemAsync(this SignedInUser actor, Guid characterId, object body)
    {
        var response = await actor.Client.PostAsJsonAsync(InventoryUrl(characterId), body);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<CharacterItemDto>())!;
    }

    public static async Task<InventoryDto> GetInventoryAsync(this SignedInUser actor, Guid characterId)
    {
        var response = await actor.Client.GetAsync(InventoryUrl(characterId));
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<InventoryDto>())!;
    }

    public static async Task<CharacterDetailDto> GetCharacterAsync(this SignedInUser actor, Guid characterId)
    {
        var response = await actor.Client.GetAsync(CharacterUrl(characterId));
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    public static async Task<HttpResponseMessage> PatchItemAsync(this SignedInUser actor, Guid characterId, Guid itemId, object body) =>
        await actor.Client.PatchAsJsonAsync($"{InventoryUrl(characterId)}/{itemId}", body);

    public static async Task<ChangeRequestDto> ApproveAsync(this SignedInUser dm, Guid requestId)
    {
        var response = await dm.Client.PostAsync($"/api/v1/change-requests/{requestId}/approve", null);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
    }
}
