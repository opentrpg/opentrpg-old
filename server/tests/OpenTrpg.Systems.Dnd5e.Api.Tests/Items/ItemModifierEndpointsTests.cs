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

[Collection(CatalogCollection.Name)]
public partial class ItemModifierEndpointsTests(CatalogApiFactory factory)
{
    private static readonly object AgileGloves = new
    {
        name = "Guantes ágiles",
        category = "MagicItem",
        system = new { modifiers = new[] { new { kind = "AbilityBonus", target = "dex", value = 3 } } },
    };

    [Fact]
    public async Task Homebrew_returns_its_modifiers()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var item = await s.Dm.CreateHomebrewAsync(s.CampaignId, AgileGloves);

        var modifier = Assert.Single(item.Modifiers);
        Assert.Equal(("AbilityBonus", "dex", 3), (modifier.Kind, modifier.Target, modifier.Value));
        var detail = await s.Player.Client.GetFromJsonAsync<ItemDetailDto>($"{ItemTestHelpers.ItemsUrl(s.CampaignId)}/{item.Id}");
        Assert.Equal(item.Modifiers, detail!.Modifiers);
    }

    [Fact]
    public async Task Equipping_a_dex_bonus_item_raises_dex_and_unequipping_lowers_it()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, dex: 14);
        var template = await s.Dm.CreateHomebrewAsync(s.CampaignId, AgileGloves);
        var gloves = await s.Player.AddItemAsync(character.Id, new { templateId = template.Id, quantity = 1 });
        Assert.Equal("AbilityBonus", Assert.Single(gloves.Effective.Modifiers).Kind);
        Assert.Equal(14, (await s.Player.GetCharacterAsync(character.Id)).Sheet.Abilities["dex"].Score);

        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, gloves.Id, new { equipped = true })).StatusCode);

        var equipped = (await s.Player.GetCharacterAsync(character.Id)).Sheet;
        Assert.Equal((17, 3, false), (equipped.Abilities["dex"].Score, equipped.Abilities["dex"].Modifier, equipped.Abilities["dex"].Overridden));
        Assert.Equal(13, equipped.ArmorClass);
        var effect = Assert.Single(equipped.ItemEffects);
        Assert.Equal(("Guantes ágiles", "AbilityBonus", "dex", 3), (effect.ItemName, effect.Kind, effect.Target, effect.Value));
        Assert.Equal("17 = base:Base score 14, item:Guantes ágiles 3", Text(equipped.Breakdowns["ability.dex"]));
        Assert.Equal(equipped.ArmorClass, equipped.Breakdowns["armorClass"].Total);

        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, gloves.Id, new { equipped = false })).StatusCode);

        var unequipped = (await s.Player.GetCharacterAsync(character.Id)).Sheet;
        Assert.Equal(14, unequipped.Abilities["dex"].Score);
        Assert.Empty(unequipped.ItemEffects);
    }

    [Fact]
    public async Task An_item_that_requires_attunement_applies_only_when_attuned()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, str: 10);
        var template = await s.Dm.CreateHomebrewAsync(s.CampaignId, new
        {
            name = "Cinturón de fuerza",
            category = "MagicItem",
            system = new { requiresAttunement = true, modifiers = new[] { new { kind = "AbilitySet", target = "str", value = 21 } } },
        });
        var belt = await s.Player.AddItemAsync(character.Id, new { templateId = template.Id, quantity = 1 });

        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, belt.Id, new { equipped = true })).StatusCode);
        Assert.Equal(10, (await s.Player.GetCharacterAsync(character.Id)).Sheet.Abilities["str"].Score);

        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, belt.Id, new { system = new { attuned = true } })).StatusCode);
        var detail = await s.Player.GetCharacterAsync(character.Id);
        Assert.Equal(21, detail.Sheet.Abilities["str"].Score);
        Assert.Equal(21 * InventoryCapacityPerStrength, detail.Inventory.CarryCapacityLb);
    }

    [Fact]
    public async Task Losing_a_hit_points_item_caps_the_current_hit_points()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, con: 10);
        var template = await s.Dm.CreateHomebrewAsync(s.CampaignId, new
        {
            name = "Amuleto vital",
            category = "MagicItem",
            system = new { modifiers = new[] { new { kind = "HitPointsMaxBonus", target = (string?)null, value = 10 } } },
        });
        var amulet = await s.Player.AddItemAsync(character.Id, new { templateId = template.Id, quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, amulet.Id, new { equipped = true })).StatusCode);
        var activated = await s.Dm.ActivateAsync(character.Id);
        Assert.Equal(HttpStatusCode.OK, activated.StatusCode);
        var active = (await activated.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal((20, 20), (active.Sheet.HitPointsMax, active.HitPointsCurrent));

        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, amulet.Id, new { equipped = false })).StatusCode);

        var detail = await s.Player.GetCharacterAsync(character.Id);
        Assert.Equal((10, 10), (detail.Sheet.HitPointsMax, detail.HitPointsCurrent));
        var heal = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/combat", new { hitPointsCurrent = 10 });
        Assert.Equal(HttpStatusCode.OK, heal.StatusCode);
    }

    private static async Task AssertStrengthRaisedAsync(SignedInUser player, Guid characterId, string itemName)
    {
        var detail = await player.GetCharacterAsync(characterId);
        var sheet = detail.Sheet;
        Assert.Equal((16, 3), (sheet.Abilities["str"].Score, sheet.Abilities["str"].Modifier));
        Assert.Equal($"16 = base:Base score 14, item:{itemName} 2", Text(sheet.Breakdowns["ability.str"]));
        var save = sheet.SavingThrows["str"];
        Assert.Equal(3 + (save.Proficient ? sheet.ProficiencyBonus : 0), save.Value);
        Assert.Equal(3, sheet.Skills.Single(k => k.Index == "athletics").Value);
        Assert.Equal(16 * InventoryCapacityPerStrength, detail.Inventory.CarryCapacityLb);
        Assert.Equal(itemName, Assert.Single(sheet.ItemEffects).ItemName);
    }

    private const int InventoryCapacityPerStrength = 15;

    private static string Text(ValueBreakdownDto breakdown)
    {
        Assert.Equal(breakdown.Total, breakdown.Parts.Sum(p => p.Value));
        return $"{breakdown.Total} = {string.Join(", ", breakdown.Parts.Select(p => $"{p.Source}:{p.Label} {p.Value}"))}";
    }

    private static async Task<CharacterDetailDto> SetupAsync(
        SignedInUser player,
        Guid campaignId,
        int str = 10,
        int dex = 10,
        int con = 10,
        string? weaponProficiency = null)
    {
        var character = await player.CreateCharacterAsync(campaignId);
        var patch = await player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", level = 1 } },
            baseAbilities = new { str, dex, con, @int = 10, wis = 10, cha = 10 },
            applyRacialBonuses = false,
            proficiencies = weaponProficiency is null
                ? null
                : new[] { new { type = "Weapon", key = weaponProficiency } },
        });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        return (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
