using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

[Collection(CatalogCollection.Name)]
public partial class CombatEndpointsTests(CatalogApiFactory factory)
{
    [Fact]
    public async Task Fighter_with_an_equipped_longsword_gets_its_attack_in_the_combat_summary()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, "fighter", 1, new { str = 16, dex = 10, con = 14, @int = 10, wis = 10, cha = 10 }, "martial-weapons");
        var sword = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Longsword"), quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(character.Id, sword.Id, new { equipped = true })).StatusCode);

        var combat = (await s.Player.GetCharacterAsync(character.Id)).Combat;

        var attack = combat.Attacks[0];
        Assert.Equal((sword.Id, "Longsword", 5, "1d8+3", "1d10+3", "Slashing"),
            (attack.ItemId, attack.Name, attack.AttackBonus, attack.Damage, attack.VersatileDamage, attack.DamageType));
        Assert.Contains("versatile", attack.Properties);
        Assert.Equal("Unarmed Strike", combat.Attacks[^1].Name);
        Assert.Equal("1+3", combat.Attacks[^1].Damage);
        Assert.Empty(combat.ClassPanels);
        Assert.Empty(combat.SpellSlots);
        Assert.Null(combat.PactSlots);
        Assert.Contains(combat.Resources, r => r.Key == "second-wind");
    }

    [Fact]
    public async Task Unequipped_weapons_are_not_attacks()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, "fighter", 1, new { str = 16, dex = 10, con = 14, @int = 10, wis = 10, cha = 10 }, "martial-weapons");
        await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Longsword"), quantity = 1 });

        var combat = (await s.Player.GetCharacterAsync(character.Id)).Combat;

        Assert.Equal("Unarmed Strike", Assert.Single(combat.Attacks).Name);
    }

    [Fact]
    public async Task Quick_consumables_include_potions()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var potion = await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Potion of Healing"), quantity = 2 });
        await s.Player.AddItemAsync(character.Id, new { templateId = await s.Player.SrdItemIdAsync("Longsword"), quantity = 1 });

        var combat = (await s.Player.GetCharacterAsync(character.Id)).Combat;

        var consumable = Assert.Single(combat.QuickConsumables);
        Assert.Equal((potion.Id, "Potion of Healing", 2, (int?)null), (consumable.ItemId, consumable.Name, consumable.Quantity, consumable.Charges));
    }

    [Fact]
    public async Task Barbarian_3_panel_has_rage_bonus_and_uses()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, "barbarian", 3, new { str = 16, dex = 14, con = 16, @int = 8, wis = 10, cha = 10 });

        var panel = Assert.Single((await s.Player.GetCharacterAsync(character.Id)).Combat.ClassPanels);

        Assert.Equal(("barbarian", 3), (panel.ClassIndex, panel.Level));
        var data = (JsonElement)panel.Data;
        Assert.Equal(2, data.GetProperty("rageDamageBonus").GetInt32());
        Assert.Equal(3, data.GetProperty("rageUses").GetProperty("max").GetInt32());
        Assert.Equal(0, data.GetProperty("rageUses").GetProperty("used").GetInt32());
        Assert.True(data.GetProperty("recklessAttack").GetBoolean());
        Assert.Equal(0, data.GetProperty("brutalCriticalDice").GetInt32());
        Assert.Equal(10 + 2 + 3, data.GetProperty("unarmoredDefenseAc").GetInt32());
    }

    [Fact]
    public async Task Wizard_summary_has_slots_panel_and_arcane_recovery_once_per_long_rest()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var character = await SetupAsync(s.Player, s.CampaignId, "wizard", 5, new { str = 8, dex = 14, con = 12, @int = 18, wis = 10, cha = 10 });
        await PatchSheetAsync(s.Player, character.Id, new
        {
            spells = new[]
            {
                new { spellIndex = "fire-bolt", classIndex = "wizard", isPrepared = true },
                new { spellIndex = "magic-missile", classIndex = "wizard", isPrepared = true },
                new { spellIndex = "shield", classIndex = "wizard", isPrepared = false },
            },
        });

        var combat = (await s.Player.GetCharacterAsync(character.Id)).Combat;

        Assert.Equal([(1, 4), (2, 3), (3, 2)], combat.SpellSlots.Select(x => (x.Level, x.Max)));
        var once = Assert.Single(combat.OnceSinceLongRest);
        Assert.Equal(("arcane-recovery", false), (once.Key, once.Used));
        var data = (JsonElement)Assert.Single(combat.ClassPanels).Data;
        Assert.Equal(["magic-missile", "shield"], data.GetProperty("spellbook").EnumerateArray().Select(e => e.GetString()));
        Assert.Equal(["magic-missile"], data.GetProperty("prepared").EnumerateArray().Select(e => e.GetString()));
        Assert.Equal(9, data.GetProperty("preparedMax").GetInt32());
        Assert.False(data.GetProperty("arcaneRecovery").GetProperty("used").GetBoolean());
        Assert.Equal(3, data.GetProperty("arcaneRecovery").GetProperty("slotLevelsRecoverable").GetInt32());
    }

    [Fact]
    public async Task Class_resources_name_the_srd_feature_that_grants_them()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var fighter = await SetupAsync(s.Player, s.CampaignId, "fighter", 2, new { str = 16, dex = 10, con = 14, @int = 10, wis = 10, cha = 10 });

        var resources = (await s.Player.GetCharacterAsync(fighter.Id)).Combat.Resources;

        Assert.Equal(("feature", "second-wind"), (resources.Single(r => r.Key == "second-wind").SourceKind, resources.Single(r => r.Key == "second-wind").SourceIndex));
        Assert.Equal("action-surge-1-use", resources.Single(r => r.Key == "action-surge").SourceIndex);
        Assert.All(resources, r => Assert.Null(r.SourceDescription));
    }

    private static string ActionUrl(Guid id, string action) => $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/class-actions/{action}";

    private static async Task<CharacterDetailDto> SetupAsync(SignedInUser owner, Guid campaignId, string classIndex, int level, object scores, params string[] weapons)
    {
        var character = await owner.CreateCharacterAsync(campaignId, classIndex);
        return await PatchSheetAsync(owner, character.Id, new
        {
            classes = new[] { new { classIndex, level } },
            baseAbilities = scores,
            applyRacialBonuses = false,
            proficiencies = weapons.Select(key => new { type = "Weapon", key, expertise = false }).ToArray(),
        });
    }

    private static async Task<CharacterDetailDto> PatchSheetAsync(SignedInUser actor, Guid id, object patch)
    {
        var response = await actor.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", patch);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static string CastUrl(Guid id, string spellIndex) => $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/spells/{spellIndex}/cast";

    private static async Task<SpellCastResultDto> CastAsync(SignedInUser actor, Guid id, string spellIndex, object? body)
    {
        var response = await actor.Client.PostAsJsonAsync(CastUrl(id, spellIndex), body ?? new { });
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<SpellCastResultDto>())!;
    }

    private static async Task<T> ActionAsync<T>(SignedInUser actor, Guid id, string action, object? body = null)
    {
        var response = body is null
            ? await actor.Client.PostAsync(ActionUrl(id, action), null)
            : await actor.Client.PostAsJsonAsync(ActionUrl(id, action), body);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }
}
