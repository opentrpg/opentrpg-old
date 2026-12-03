using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.OriginChoices;

[Collection(CatalogCollection.Name)]
public sealed class FirstClassProficienciesTests(CatalogApiFactory factory)
{
    private static readonly object Scores = new { str = 16, dex = 14, con = 14, @int = 10, wis = 10, cha = 10 };

    [Fact]
    public async Task A_created_fighter_is_proficient_with_its_martial_weapons_and_every_armor()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId);
        await PatchAsync(s.Player, hero.Id, Creation("fighter", "str", "con", "athletics"));
        await PatchAsync(s.Player, hero.Id, Creation("fighter", "str", "con", "athletics"));
        var axe = await s.Player.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync("Greataxe"), quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, axe.Id, new { equipped = true })).StatusCode);

        var detail = await s.Player.GetCharacterAsync(hero.Id);

        Assert.Equal(5, Assert.Single(detail.Combat.Attacks, a => a.Name == "Greataxe").AttackBonus);
        Assert.Equal(["all-armor", "shields"], Keys(detail, "Armor"));
        Assert.Equal(["martial-weapons", "simple-weapons"], Keys(detail, "Weapon"));
        Assert.All(detail.Proficiencies.Where(p => p.Type is "Armor" or "Weapon"), p => Assert.Equal("Class", p.Source));
    }

    [Fact]
    public async Task Each_first_class_brings_its_own_weapons_armor_and_tools_and_a_changed_class_drops_the_old_ones()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId);
        await PatchAsync(s.Player, hero.Id, Creation("rogue", "dex", "int", "stealth"));

        var rogue = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Equal(["light-armor"], Keys(rogue, "Armor"));
        Assert.Equal(["crossbow-hand", "longsword", "rapier", "shortsword", "simple-weapons"], Keys(rogue, "Weapon"));
        Assert.Equal(["thieves-tools"], Keys(rogue, "Tool"));
        var crossbow = await s.Player.AddItemAsync(hero.Id, new { templateId = await s.Player.SrdItemIdAsync("Crossbow, hand"), quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, crossbow.Id, new { equipped = true })).StatusCode);
        Assert.Equal(4, Assert.Single((await s.Player.GetCharacterAsync(hero.Id)).Combat.Attacks, a => a.Name == "Crossbow, hand").AttackBonus);

        await PatchAsync(s.Player, hero.Id, new { classes = new[] { new { classIndex = "wizard", level = 1 } } });
        var wizard = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Empty(Keys(wizard, "Armor"));
        Assert.Empty(Keys(wizard, "Tool"));
        Assert.Equal(["crossbow-light", "dagger", "dart", "quarterstaff", "sling"], Keys(wizard, "Weapon"));
    }

    private static object Creation(string classIndex, string save1, string save2, string skill) => new
    {
        classes = new[] { new { classIndex, level = 1 } },
        baseAbilities = Scores,
        applyRacialBonuses = false,
        proficiencies = new[]
        {
            new { type = "SavingThrow", key = save1, expertise = false, source = "Class" },
            new { type = "SavingThrow", key = save2, expertise = false, source = "Class" },
            new { type = "Skill", key = skill, expertise = false, source = "Class" },
        },
    };

    private static List<string> Keys(CharacterDetailDto detail, string type) =>
        detail.Proficiencies.Where(p => p.Type == type).Select(p => p.Key).Order(StringComparer.Ordinal).ToList();

    private static async Task PatchAsync(SignedInUser actor, Guid id, object patch)
    {
        var response = await actor.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", patch);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
    }
}
