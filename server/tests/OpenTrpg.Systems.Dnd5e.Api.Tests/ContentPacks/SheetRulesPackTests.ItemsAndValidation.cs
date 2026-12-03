using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks.SheetRulesPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class SheetRulesPackTests
{
    [Fact]
    public async Task A_feat_resistance_choice_offers_damage_types_and_the_sheet_shows_the_pick()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, "fighter", 3, new { str = 15, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 }, "champion");
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { hero.Id } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
        var levelUp = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/level-up";
        var plan = await GetAsync<LevelUpPlanDto>(s.Player.Client, $"{levelUp}?classIndex=fighter");
        var element = plan.Choices.Single(c => c.Key == $"{I("elemental")}/elemento");
        Assert.Equal("Resistance", element.Kind);
        Assert.Equal(["cold", "fire", "lightning"], element.Options.Select(o => o.Index).ToArray());
        Assert.Equal("Cold", element.Options[0].Name);

        var applied = await s.Player.Client.PostAsJsonAsync(levelUp, new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[]
            {
                new { key = plan.Choices.Single(c => c.Kind == "AsiOrFeat").Key, selected = new { feat = I("elemental") } },
                new { key = $"{I("elemental")}/elemento", selected = new[] { "lightning" } },
            },
        });
        Assert.True(applied.StatusCode == HttpStatusCode.OK, await applied.Content.ReadAsStringAsync());
        var leveled = (await applied.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Contains(leveled.Sheet.Resistances, r => r.DamageType == "lightning" && r.Label.StartsWith("Aguante elemental", StringComparison.Ordinal));
    }

    [Fact]
    public async Task Firearms_double_weapons_and_requirements_show_in_the_attacks()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, "fighter", 1, new { str = 14, dex = 14, con = 12, @int = 10, wis = 10, cha = 10 });
        var pistol = await EquipAsync(s, hero.Id, "Pistola de ejemplo");
        var mace = await EquipAsync(s, hero.Id, "Maza doble de ejemplo");

        var armed = await s.Player.GetCharacterAsync(hero.Id);

        var shot = Assert.Single(armed.Combat.Attacks, a => a.ItemId == pistol);
        Assert.Equal("1d8", shot.Damage);
        Assert.DoesNotContain(shot.DamageBreakdown.Parts, p => p.Source == "ability");
        Assert.Contains("Requires Dexterity 16; you have 14.", shot.Warnings);
        var profiles = armed.Combat.Attacks.Where(a => a.ItemId == mace).Select(a => a.Name).ToList();
        Assert.Equal(["Maza doble de ejemplo", "Maza doble (mango)"], profiles);
        Assert.StartsWith("1d4", armed.Combat.Attacks.Single(a => a.Name == "Maza doble (mango)").Damage, StringComparison.Ordinal);
    }

    [Fact]
    public async Task Only_the_listed_classes_attune_to_a_restricted_item()
    {
        var s = await ScenarioAsync();
        var fighter = await DraftAsync(s, "fighter", 1, LookoutScores);
        var lookout = await DraftAsync(s, I("vigia"), 1, LookoutScores);
        var amulet = await s.Player.SrdItemIdAsync("Amuleto de ejemplo");

        var foreign = await s.Dm.AddItemAsync(fighter.Id, new { templateId = amulet, quantity = 1 });
        var refused = await s.Player.PatchItemAsync(fighter.Id, foreign.Id, new { system = new { attuned = true } });
        Assert.True(refused.StatusCode is HttpStatusCode.BadRequest or HttpStatusCode.UnprocessableEntity, refused.StatusCode.ToString());
        using var problem = JsonDocument.Parse(await refused.Content.ReadAsStringAsync());
        Assert.Contains("Vigía de ejemplo", problem.RootElement.GetProperty("detail").GetString(), StringComparison.Ordinal);

        var own = await s.Dm.AddItemAsync(lookout.Id, new { templateId = amulet, quantity = 1 });
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(lookout.Id, own.Id, new { system = new { attuned = true } })).StatusCode);
    }

    [Theory]
    [InlineData("firearm", "Pistola de ejemplo")]
    [InlineData("bomb", "Granada de ejemplo")]
    [InlineData("exotic", "Maza doble de ejemplo")]
    public async Task The_item_catalog_filters_exotic_weapons_firearms_and_bombs(string group, string expected)
    {
        await ImportAsync(await factory.CreateAdminClientAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(Id);

        var page = await GetAsync<PagedResult<ItemSummaryDto>>(s.Player.Client, $"{CatalogUrl}/items?group={group}&pageSize=100");

        Assert.Contains(page.Items, i => i.Name == expected);
        Assert.All(page.Items, i => Assert.Equal(Id, i.Source));
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.GetAsync($"{CatalogUrl}/items?group=legendary")).StatusCode);
    }

    [Theory]
    [InlineData("tiny", 75)]
    [InlineData("small", 150)]
    [InlineData("medium", 150)]
    [InlineData("large", 300)]
    [InlineData("gargantuan", 1200)]
    public void Carrying_capacity_depends_on_the_size(string size, int pounds) =>
        Assert.Equal(pounds, OpenTrpg.Systems.Dnd5e.Application.Items.Dnd5eInventory.CarryingCapacity(10, size));

    [Fact]
    public async Task Invalid_sheet_rules_are_reported_with_their_path()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Build();
        pack["id"] = "reglas-malas";
        var lookout = pack["classes"]![0]!;
        lookout["index"] = "reglas-malas-vigia";
        var features = lookout["levels"]![0]!["features"]!.AsArray();
        features[0]!["modifiers"]![0]!["condition"] = "wearingArmor";
        features[1]!["modifiers"]![0]!["value"] = "nivel + 2";
        features[2]!["modifiers"]![0]!["value"] = 1;
        features[3]!["modifiers"]![1]!["target"] = "burrow";
        features[4]!["modifiers"]![0]!["value"] = 11;
        features[3]!["modifiers"]![0]!["tags"] = new JsonArray("hover");
        features[3]!["modifiers"]![2]!["tags"] = new JsonArray("Hover");
        features[0]!["modifiers"]!.AsArray().Add(JsonNode.Parse("""{ "kind": "MartialArts", "weapons": ["shortsword"] }"""));
        features[1]!["modifiers"]!.AsArray().Add(JsonNode.Parse("""{ "kind": "AttackBonus", "value": 1, "simpleMelee": true }"""));
        lookout["saveDc"] = new JsonObject { ["name"] = "CD", ["ability"] = "luck" };
        var race = pack["races"]![0]!;
        race["index"] = "reglas-malas-escamado";
        race["grants"]!["immunities"] = new JsonArray("lava");
        race["grants"]!["conditionImmunities"] = new JsonArray("sleepy");
        race["grants"]!["size"] = "colossal";
        race["grants"]!["naturalWeapons"]![0]!["damage"] = "1d7";
        pack["feats"]![1]!["choices"]![0]!["from"] = new JsonArray("cold", "lava");
        var items = pack["items"]!.AsArray();
        items[0]!["weapon"]!["requires"] = new JsonObject { ["luck"] = 12 };
        items[1]!["weapon"]!["alternate"]!["range"] = "orbital";
        items[3]!["requiresAttunement"] = false;
        pack["feats"]![0]!["index"] = "reglas-malas-renuncia";
        pack["feats"]![1]!["index"] = "reglas-malas-elemental";
        for (var i = 0; i < items.Count; i++)
        {
            items[i]!["index"] = $"reglas-malas-{i}";
        }

        var errors = await ImportErrorsAsync(admin, pack);
        var all = string.Join("\n", errors);

        foreach (var path in new[]
                 {
                     "classes[0].levels[0].features[0].modifiers[0].condition",
                     "classes[0].levels[0].features[1].modifiers[0].value",
                     "classes[0].levels[0].features[2].modifiers[0]",
                     "classes[0].levels[0].features[3].modifiers[1]",
                     "classes[0].levels[0].features[4].modifiers[0]",
                     "classes[0].levels[0].features[3].modifiers[0].tags",
                     "classes[0].levels[0].features[3].modifiers[2].tags[0]",
                     "classes[0].levels[0].features[0].modifiers[1].dieByLevel",
                     "classes[0].levels[0].features[1].modifiers[1]",
                     "classes[0].saveDc[0].ability",
                     "races[0].grants.immunities[0]",
                     "races[0].grants.conditionImmunities[0]",
                     "races[0].grants.size",
                     "races[0].grants.naturalWeapons[0].damage",
                     "feats[1].choices[0].from[1]",
                     "items[0].weapon.requires.luck",
                     "items[1].weapon.alternate.range",
                     "items[3].attunementClasses",
                 })
        {
            Assert.True(errors.Any(e => e.StartsWith($"{path}:", StringComparison.Ordinal)), $"{path}\n{all}");
        }
    }

    [Fact]
    public async Task Character_rule_modifiers_are_refused_on_items()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Build();
        pack["id"] = "reglas-objeto";
        pack.Remove("classes");
        pack.Remove("races");
        pack.Remove("feats");
        var amulet = pack["items"]![3]!;
        amulet["attunementClasses"] = null;
        amulet["modifiers"] = new JsonArray(new JsonObject { ["kind"] = "CriticalRange", ["value"] = 19 });
        var items = pack["items"]!.AsArray();
        for (var i = 0; i < items.Count; i++)
        {
            items[i]!["index"] = $"reglas-objeto-{i}";
        }

        var errors = await ImportErrorsAsync(admin, pack);

        Assert.Contains(errors, e => e.StartsWith("items[3].modifiers[0]", StringComparison.Ordinal));
    }
}
