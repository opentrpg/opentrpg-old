using System.Net.Http.Json;
using System.Runtime.CompilerServices;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Characters;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Core.Api.Tests.Regression;

internal sealed partial class RegressionRun
{
    private async Task RestRequestsAsync(string c, string id)
    {
        var url = $"/api/v1/characters/{id}/rest-requests";
        var shortRest = await Step("rest-request.create.short", _player, HttpMethod.Post, url, new { kind = "short", hitDice = new Dictionary<string, int> { ["wizard"] = 1 } });
        await Step("rest-request.list", _dm, HttpMethod.Get, $"/api/v1/campaigns/{c}/rest-requests");
        await Step("rest-request.get", _player, HttpMethod.Get, $"/api/v1/rest-requests/{Id(shortRest, "id")}");
        await Step("rest-request.approve.short", _dm, HttpMethod.Post, $"/api/v1/rest-requests/{Id(shortRest, "id")}/approve", new { comment = "Vale" });
        var longRest = await Step("rest-request.create.long", _player, HttpMethod.Post, url, new { kind = "long" });
        await Step("rest-request.reject", _dm, HttpMethod.Post, $"/api/v1/rest-requests/{Id(longRest, "id")}/reject", new { comment = "Aún no" });
        await Step("rest-request.create.long.2", _player, HttpMethod.Post, url, new { kind = "long" });
        await Step("rest-request.cancel", _player, HttpMethod.Delete, url);
        var longRest2 = await Step("rest-request.create.long.3", _player, HttpMethod.Post, url, new { kind = "long" });
        await Step("rest-request.approve.long", _dm, HttpMethod.Post, $"/api/v1/rest-requests/{Id(longRest2, "id")}/approve");
        await Step("character.get.after-rests", _player, HttpMethod.Get, $"/api/v1/characters/{id}");
    }

    private async Task HomebrewAndShopsAsync(string c, string id)
    {
        var items = $"/api/v1/campaigns/{c}/items";
        var homebrew = await Step("homebrew.create", _dm, HttpMethod.Post, items, new
        {
            name = "Espada de prueba",
            category = "Weapon",
            subcategory = "Martial Melee",
            cost = 1500,
            weight = 3,
            description = new[] { "Una espada." },
            system = new
            {
                rarity = "Uncommon",
                requiresAttunement = true,
                damage = new { dice = "1d8", type = "slashing", versatile = "1d10" },
                properties = new[] { "versatile" },
                modifiers = new[] { new { kind = "AttackBonus", target = (string?)null, value = 1 } },
            },
        });
        var template = Id(homebrew, "id");
        await Step("homebrew.list", _dm, HttpMethod.Get, items);
        await Step("homebrew.get", _player, HttpMethod.Get, $"{items}/{template}");
        await Step("homebrew.patch", _dm, HttpMethod.Patch, $"{items}/{template}", new { cost = 2000, description = new[] { "Una espada mejor." } });
        await Step("catalog.item.homebrew", _player, HttpMethod.Get, $"/api/v1/systems/dnd5e/catalog/items/{template}");

        var shop = await Step("shop.create", _dm, HttpMethod.Post, $"/api/v1/campaigns/{c}/shops", new { name = "Herrería", description = "Armas", buybackPercent = 50 });
        var shopUrl = $"/api/v1/shops/{Id(shop, "id")}";
        await Step("shop.open", _dm, HttpMethod.Patch, shopUrl, new { isOpen = true });
        var shopItem = await Step("shop.item.add", _dm, HttpMethod.Post, $"{shopUrl}/items", new { templateId = template, price = 2000, stock = 2 });
        await Step("shop.item.bulk", _dm, HttpMethod.Post, $"{shopUrl}/items/bulk", new { items = new[] { new { templateId = _ids["longsword"], price = 1500 } } });
        await Step("shop.item.patch", _dm, HttpMethod.Patch, $"{shopUrl}/items/{Id(shopItem, "id")}", new { price = 1800 });
        await Step("shop.get", _player, HttpMethod.Get, shopUrl);
        await Step("shops.list", _player, HttpMethod.Get, $"/api/v1/campaigns/{c}/shops");
        var bought = await Step("shop.buy", _player, HttpMethod.Post, $"{shopUrl}/buy", new { characterId = id, shopItemId = Id(shopItem, "id"), quantity = 1 });
        var boughtItem = FindItem(bought?["inventory"], template, last: true);
        await Step("inventory.attune", _player, HttpMethod.Patch, $"/api/v1/characters/{id}/inventory/{boughtItem}", new { equipped = true, system = new { attuned = true } });
        await Step("character.get.after-buy", _player, HttpMethod.Get, $"/api/v1/characters/{id}");
        await Step("shop.sell", _player, HttpMethod.Post, $"{shopUrl}/sell", new { characterId = id, itemId = boughtItem, quantity = 1 });
        await Step("transactions.list", _dm, HttpMethod.Get, $"/api/v1/campaigns/{c}/transactions");
        await Step("shop.item.delete", _dm, HttpMethod.Delete, $"{shopUrl}/items/{Id(shopItem, "id")}");
        await Step("shop.delete", _dm, HttpMethod.Delete, shopUrl);
        await Step("homebrew.delete", _dm, HttpMethod.Delete, $"{items}/{template}");
    }

    private async Task StashAndMessagesAsync(string c, string id)
    {
        var stash = $"/api/v1/campaigns/{c}/stash";
        await Step("stash.get", _player, HttpMethod.Get, stash);
        var added = await Step("stash.item.add", _dm, HttpMethod.Post, $"{stash}/items", new { templateId = _ids["longsword"], quantity = 2, notes = "Del dragón" });
        var stashItem = Id(added, "id");
        await Step("stash.item.patch", _dm, HttpMethod.Patch, $"{stash}/items/{stashItem}", new { quantity = 3 });
        await Step("stash.item.take", _player, HttpMethod.Post, $"{stash}/items/{stashItem}/take", new { characterId = id, quantity = 1 });
        var inventory = await Step("inventory.get.after-stash", _player, HttpMethod.Get, $"/api/v1/characters/{id}/inventory");
        var characterItem = FindItem(inventory, _ids["longsword"], last: true);
        await Step("stash.item.return", _player, HttpMethod.Post, $"{stash}/items/return", new { characterId = id, characterItemId = characterItem, quantity = 1 });
        await Step("stash.money", _dm, HttpMethod.Post, $"{stash}/money", new { delta = 1000 });
        await Step("stash.money.split", _dm, HttpMethod.Post, $"{stash}/money/split");
        await Step("stash.item.delete", _dm, HttpMethod.Delete, $"{stash}/items/{stashItem}");

        var messages = $"/api/v1/campaigns/{c}/messages";
        await Step("message.send", _dm, HttpMethod.Post, messages, new { characterIds = new[] { id }, body = "Mensaje secreto" });
        var inbox = await Step("message.list", _player, HttpMethod.Get, messages);
        await Step("message.unread", _player, HttpMethod.Get, $"{messages}/unread-count");
        var first = inbox is JsonArray list ? list.FirstOrDefault() : inbox?["items"]?.AsArray().FirstOrDefault();
        await Step("message.read", _player, HttpMethod.Post, $"/api/v1/messages/{Id(first, "id")}/read");
    }

    private async Task OwnershipAsync(string c, string id)
    {
        var url = $"/api/v1/characters/{id}";
        await Step("character.portrait.clear", _player, HttpMethod.Patch, $"{url}/portrait", new { fileId = (Guid?)null });
        await Step("character.owner.npc", _dm, HttpMethod.Put, $"{url}/owner", new { ownerUserId = (Guid?)null });
        await Step("character.owner.player", _dm, HttpMethod.Put, $"{url}/owner", new { ownerUserId = _player.Id });
        await Step("character.list.final", _dm, HttpMethod.Get, $"/api/v1/campaigns/{c}/characters");
        await Step("character.get.final", _dm, HttpMethod.Get, url);

        var npc = await Step("character.create.npc", _dm, HttpMethod.Post, $"/api/v1/campaigns/{c}/characters", new JsonObject { ["name"] = "PNJ", ["ownerUserId"] = null });
        var npcId = Id(npc, "id");
        Remember(Guid.Parse(npcId), "npc");
        await Step("character.activate.npc", _dm, HttpMethod.Post, $"/api/v1/characters/{npcId}/activate");
        await Step("character.get.npc", _dm, HttpMethod.Get, $"/api/v1/characters/{npcId}");
        await Step("character.delete.npc", _dm, HttpMethod.Delete, $"/api/v1/characters/{npcId}");
        await Step("character.get.npc.deleted", _dm, HttpMethod.Get, $"/api/v1/characters/{npcId}");
    }

    private static string Dnd5e(string coreUrl) => coreUrl.Replace("/api/v1/", "/api/v1/systems/dnd5e/", StringComparison.Ordinal);

    private static string FindItem(JsonNode? inventory, string templateId, bool last)
    {
        var matches = inventory?["items"]?.AsArray()
            .Where(i => i?["templateId"]?.GetValue<string>() == templateId)
            .ToList() ?? [];
        var item = last ? matches.LastOrDefault() : matches.FirstOrDefault();
        return item?["id"]?.GetValue<string>() ?? Guid.Empty.ToString();
    }
}
