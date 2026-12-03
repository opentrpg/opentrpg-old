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
    private async Task CatalogAsync()
    {
        const string catalog = "/api/v1/systems/dnd5e/catalog";
        await Step("catalog.attribution", _player, HttpMethod.Get, $"{catalog}/attribution");
        await Step("catalog.classes", _player, HttpMethod.Get, $"{catalog}/classes");
        await Step("catalog.class", _player, HttpMethod.Get, $"{catalog}/classes/wizard");
        await Step("catalog.races", _player, HttpMethod.Get, $"{catalog}/races");
        await Step("catalog.race", _player, HttpMethod.Get, $"{catalog}/races/dwarf");
        await Step("catalog.spells", _player, HttpMethod.Get, $"{catalog}/spells?search=fire&pageSize=10");
        await Step("catalog.spell", _player, HttpMethod.Get, $"{catalog}/spells/fire-bolt");
        await Step("catalog.creatures", _player, HttpMethod.Get, $"{catalog}/creatures?q=wolf");
        await Step("catalog.creature", _player, HttpMethod.Get, $"{catalog}/creatures/wolf");
        var items = await Step("catalog.items", _player, HttpMethod.Get, $"{catalog}/items?search=Longsword&pageSize=5");
        _ids["longsword"] = items!["items"]!.AsArray().First(i => i!["name"]!.GetValue<string>() == "Longsword")!["id"]!.GetValue<string>();
        await Step("catalog.item", _player, HttpMethod.Get, $"{catalog}/items/{_ids["longsword"]}");
        var potions = await Step("catalog.items.potion", _player, HttpMethod.Get, $"{catalog}/items?search=Potion%20of%20Healing&pageSize=5");
        _ids["potion"] = potions!["items"]!.AsArray().First(i => i!["name"]!.GetValue<string>() == "Potion of Healing")!["id"]!.GetValue<string>();
        await Step("catalog.trinkets", _player, HttpMethod.Get, $"{catalog}/trinkets");
        await Step("catalog.roll-tables", _player, HttpMethod.Get, $"{catalog}/roll-tables");
        await Step("catalog.conditions", _player, HttpMethod.Get, $"{catalog}/conditions");
        await Step("catalog.skills", _player, HttpMethod.Get, $"{catalog}/skills");
        await Step("catalog.backgrounds", _player, HttpMethod.Get, $"{catalog}/backgrounds");
        await Step("catalog.equipment-category", _player, HttpMethod.Get, $"{catalog}/equipment-categories/arcane-foci");
        await Step("catalog.feature", _player, HttpMethod.Get, $"{catalog}/features/arcane-recovery");
        await Step("catalog.sources", _dm, HttpMethod.Get, $"{catalog}/sources");
    }

    private async Task<string> CharacterLifecycleAsync(string c)
    {
        var created = await Step("character.create", _player, HttpMethod.Post, $"/api/v1/campaigns/{c}/characters", new { name = "Regresión", system = new { heightInches = 52, weightPounds = 150 } });
        var id = Id(created, "id");
        Remember(Guid.Parse(id), "character");
        var url = $"/api/v1/characters/{id}";

        await Step("character.sheet.draft", _player, HttpMethod.Patch, $"{Dnd5e(url)}/sheet", new
        {
            raceIndex = "dwarf",
            subraceIndex = "hill-dwarf",
            backgroundIndex = "acolyte",
            alignment = "Legal bueno",
            hpMode = "Fixed",
            baseAbilities = new { str = 8, dex = 14, con = 14, @int = 15, wis = 12, cha = 10 },
            classes = new[] { new { classIndex = "wizard", subclassIndex = (string?)null, level = 1 } },
            spells = new[]
            {
                new { spellIndex = "fire-bolt", classIndex = "wizard", isPrepared = true },
                new { spellIndex = "magic-missile", classIndex = "wizard", isPrepared = true },
                new { spellIndex = "shield", classIndex = "wizard", isPrepared = true },
                new { spellIndex = "mage-armor", classIndex = "wizard", isPrepared = false },
                new { spellIndex = "sleep", classIndex = "wizard", isPrepared = false },
            },
            notes = "Notas de prueba",
            backstory = "Historia",
        });

        var origin = await Step("character.origin-choices.get", _player, HttpMethod.Get, $"{Dnd5e(url)}/origin-choices");
        await Step("character.origin-choices.put", _player, HttpMethod.Put, $"{Dnd5e(url)}/origin-choices", new JsonObject { ["choices"] = AutoAnswers(origin?["choices"]?.AsArray()) });
        await Step("character.spell-preparation.get.draft", _player, HttpMethod.Get, $"{Dnd5e(url)}/spell-preparation");
        await Step("character.get.draft", _player, HttpMethod.Get, url);
        await Step("character.list.player", _player, HttpMethod.Get, $"/api/v1/campaigns/{c}/characters");
        await Step("character.list.dm", _dm, HttpMethod.Get, $"/api/v1/campaigns/{c}/characters");
        await Step("character.summary.player", _player, HttpMethod.Get, $"/api/v1/campaigns/{c}/characters/{id}");
        await Step("character.summary.dm", _dm, HttpMethod.Get, $"/api/v1/campaigns/{c}/characters/{id}");

        var submitted = await Step("character.submit", _player, HttpMethod.Post, $"{url}/submit");
        var activate = Id(submitted, "id");
        await Step("change-requests.list", _dm, HttpMethod.Get, $"/api/v1/campaigns/{c}/change-requests");
        await Step("change-request.get", _player, HttpMethod.Get, $"/api/v1/change-requests/{activate}");
        await Step("change-request.approve.activate", _dm, HttpMethod.Post, $"/api/v1/change-requests/{activate}/approve", new { comment = "Adelante" });
        await Step("character.get.active", _player, HttpMethod.Get, url);

        var edit = await Step("character.sheet.request", _player, HttpMethod.Patch, $"{Dnd5e(url)}/sheet", new { notes = "Notas nuevas", alignment = "Neutral" });
        await Step("change-request.reject", _dm, HttpMethod.Post, $"/api/v1/change-requests/{Id(edit, "id")}/reject", new { comment = "No" });
        var edit2 = await Step("character.sheet.request.2", _player, HttpMethod.Patch, $"{Dnd5e(url)}/sheet", new { backstory = "Otra historia" });
        await Step("change-request.cancel", _player, HttpMethod.Post, $"/api/v1/change-requests/{Id(edit2, "id")}/cancel");
        var edit3 = await Step("character.sheet.request.3", _player, HttpMethod.Patch, $"{Dnd5e(url)}/sheet", new { name = "Regresión II", overrides = new[] { new { field = "speed", value = 30, note = "Botas" } } });
        await Step("change-request.approve.sheet", _dm, HttpMethod.Post, $"/api/v1/change-requests/{Id(edit3, "id")}/approve");
        await Step("character.sheet.dm", _dm, HttpMethod.Patch, $"{Dnd5e(url)}/sheet", new { notes = "Notas del DM" });
        return id;
    }

    private async Task TrackingAsync(string id)
    {
        var url = $"/api/v1/characters/{id}";
        await Step("combat.update", _player, HttpMethod.Patch, $"{Dnd5e(url)}/combat", new { temporaryHitPoints = 3, inspiration = true, conditions = new[] { new { index = "poisoned", note = "Veneno" } } });
        await Step("concentration.start", _player, HttpMethod.Post, $"{Dnd5e(url)}/concentration", new { spellIndex = "shield" });
        await Step("damage", _player, HttpMethod.Post, $"{Dnd5e(url)}/damage", new { amount = 5 });
        await Step("concentration.stop", _player, HttpMethod.Post, $"{Dnd5e(url)}/concentration", new { spellIndex = (string?)null });
        await Step("spell-slots.spend", _player, HttpMethod.Post, $"{Dnd5e(url)}/spell-slots/1/spend", new { amount = 1 });
        await Step("spell-slots.restore", _player, HttpMethod.Post, $"{Dnd5e(url)}/spell-slots/1/restore");
        await Step("spell-slots.spend.again", _player, HttpMethod.Post, $"{Dnd5e(url)}/spell-slots/1/spend");
        await Step("class-action.arcane-recovery", _player, HttpMethod.Post, $"{Dnd5e(url)}/class-actions", new { classIndex = "wizard", row = "arcane-recovery", @params = new { slotLevels = new[] { 1 } } });
        await Step("class-action.missing-row", _player, HttpMethod.Post, $"{Dnd5e(url)}/class-actions", new { classIndex = "wizard", row = "rage" });
        await Step("class-action.unknown", _player, HttpMethod.Post, $"{Dnd5e(url)}/class-actions/fly");

        var withResource = await Step("resources.add", _player, HttpMethod.Post, $"{Dnd5e(url)}/resources", new { name = "Suerte", max = 3, recharge = "LongRest" });
        var resource = Id(withResource, "id");
        await Step("resources.spend", _player, HttpMethod.Post, $"{Dnd5e(url)}/resources/{resource}/spend", new { amount = 2 });
        await Step("resources.restore", _player, HttpMethod.Post, $"{Dnd5e(url)}/resources/{resource}/restore");
        await Step("resources.rolls", _player, HttpMethod.Post, $"{Dnd5e(url)}/resources/{resource}/rolls", new { values = new[] { 1 } });
        await Step("resources.delete", _player, HttpMethod.Delete, $"{Dnd5e(url)}/resources/{resource}");

        await Step("rest.short.player", _player, HttpMethod.Post, $"{Dnd5e(url)}/rest/short", new { hitDice = new Dictionary<string, int> { ["wizard"] = 1 } });
        await Step("rest.short", _dm, HttpMethod.Post, $"{Dnd5e(url)}/rest/short", new { hitDice = new Dictionary<string, int> { ["wizard"] = 1 } });
        await Step("rest.long", _dm, HttpMethod.Post, $"{Dnd5e(url)}/rest/long");

        await Step("invalid-choices.get", _player, HttpMethod.Get, $"{Dnd5e(url)}/invalid-choices");
        await Step("invalid-choices.post", _player, HttpMethod.Post, $"{Dnd5e(url)}/invalid-choices", new { choices = Array.Empty<object>() });

        await Step("companion.set", _player, HttpMethod.Put, $"{Dnd5e(url)}/companion", new { beastIndex = "wolf", name = "Lobo" });
        await Step("companion.hp", _player, HttpMethod.Post, $"{Dnd5e(url)}/companion/hp", new { delta = -1 });
        await Step("companion.delete", _dm, HttpMethod.Delete, $"{Dnd5e(url)}/companion");

        await Step("spell-preparation.get", _player, HttpMethod.Get, $"{Dnd5e(url)}/spell-preparation");
        await Step("spell-preparation.post.player", _player, HttpMethod.Post, $"{Dnd5e(url)}/spell-preparation", new { classes = new[] { new { classIndex = "wizard", spells = new[] { "magic-missile", "shield" } } } });
        await Step("spell-preparation.post.dm", _dm, HttpMethod.Post, $"{Dnd5e(url)}/spell-preparation", new { classes = new[] { new { classIndex = "wizard", spells = new[] { "magic-missile", "sleep" } } } });
        await Step("spell-preparation.keep", _dm, HttpMethod.Post, $"{Dnd5e(url)}/spell-preparation/keep");
    }

    private async Task PartyAndLevelUpAsync(string c, string id)
    {
        var party = $"/api/v1/systems/dnd5e/campaigns/{c}/party";
        await Step("party.get", _dm, HttpMethod.Get, party);
        await Step("party.get.player", _player, HttpMethod.Get, party);
        await Step("party.adjust", _dm, HttpMethod.Post, $"{party}/adjust", new object[]
        {
            new { characterId = id, hitPointsDelta = -2, temporaryHitPoints = 1, addConditions = new[] { new { index = "prone" } }, removeConditions = new[] { "poisoned" } },
        });
        await Step("party.rest.short", _dm, HttpMethod.Post, $"{party}/rest", new { kind = "short" });
        await Step("party.rest.long", _dm, HttpMethod.Post, $"{party}/rest", new { kind = "long", characterIds = new[] { id } });
        await Step("party.grant-level", _dm, HttpMethod.Post, $"{party}/grant-level", new { characterIds = new[] { id } });
        await Step("party.revoke-level", _dm, HttpMethod.Delete, $"{party}/grant-level", new { characterIds = new[] { id } });
        await Step("party.grant-level.again", _dm, HttpMethod.Post, $"{party}/grant-level");

        var url = $"/api/v1/characters/{id}";
        var plan = await Step("level-up.plan", _player, HttpMethod.Get, $"{Dnd5e(url)}/level-up");
        await Step("level-up.plan.class", _player, HttpMethod.Get, $"{Dnd5e(url)}/level-up?classIndex=wizard");
        await Step("level-up.apply", _player, HttpMethod.Post, $"{Dnd5e(url)}/level-up", new JsonObject
        {
            ["classIndex"] = "wizard",
            ["hitPointsRolled"] = 4,
            ["choices"] = AutoAnswers(plan?["choices"]?.AsArray()),
        });
        await Step("character.get.after-level-up", _player, HttpMethod.Get, url);
    }

    private async Task InventoryAsync(string c, string id)
    {
        var url = $"/api/v1/characters/{id}";
        await Step("inventory.get", _player, HttpMethod.Get, $"{url}/inventory");
        var sword = await Step("inventory.add.dm", _dm, HttpMethod.Post, $"{url}/inventory", new { templateId = _ids["longsword"], quantity = 1 });
        var swordId = Id(sword, "id");
        await Step("inventory.equip", _player, HttpMethod.Patch, $"{url}/inventory/{swordId}", new { equipped = true, notes = "Heredada" });
        var request = await Step("inventory.add.player", _player, HttpMethod.Post, $"{url}/inventory", new { templateId = _ids["potion"], quantity = 2 });
        await Step("change-request.approve.add-item", _dm, HttpMethod.Post, $"/api/v1/change-requests/{Id(request, "id")}/approve");
        var inventory = await Step("inventory.get.after", _player, HttpMethod.Get, $"{url}/inventory");
        var potion = FindItem(inventory, _ids["potion"], last: false);
        await Step("inventory.use", _player, HttpMethod.Post, $"{url}/inventory/{potion}/use");
        await Step("inventory.remove.player", _player, HttpMethod.Delete, $"{url}/inventory/{swordId}");
        await Step("money.dm", _dm, HttpMethod.Post, $"{url}/money", new { delta = 5000, reason = "Botín" });
        var money = await Step("money.player", _player, HttpMethod.Post, $"{url}/money", new { delta = -100, reason = "Gasto" });
        await Step("change-request.approve.money", _dm, HttpMethod.Post, $"/api/v1/change-requests/{Id(money, "id")}/approve");
        await Step("change-requests.list.after", _dm, HttpMethod.Get, $"/api/v1/campaigns/{c}/change-requests");
        await Step("character.get.after-inventory", _player, HttpMethod.Get, url);
    }
}
