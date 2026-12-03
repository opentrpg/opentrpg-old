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
using OpenTrpg.Systems.Dnd5e.Application.Campaigns;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using static OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks.CreationPack;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class ContentPackCreationApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class ContentPackCreationTests(ContentPackCreationApiFactory factory) : IClassFixture<ContentPackCreationApiFactory>
{
    [Fact]
    public async Task Exotic_weapons_firearms_and_bombs_need_their_own_proficiencies()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportAsync(admin);

        var scythe = await ItemAsync(admin, "guadaña doble");
        Assert.Equal("Exotic Melee", scythe.Subcategory);
        var armor = await ItemAsync(admin, "coraza de runas");
        Assert.Equal("Medium Armor", armor.Subcategory);
        Assert.Contains("exotic", armor.Properties);

        var s = await ScenarioAsync();
        var martial = await ArmedAsync(s, "martial-weapons");
        Assert.All(martial.Combat.Attacks.Where(a => a.ItemId is not null), a => Assert.DoesNotContain(a.AttackBreakdown.Parts, p => p.Source == "proficiency"));

        var expert = await ArmedAsync(s, "exotic-weapons", "exotic-firearms", "bombs");
        Assert.All(expert.Combat.Attacks.Where(a => a.ItemId is not null), a => Assert.Contains(a.AttackBreakdown.Parts, p => p.Source == "proficiency"));

        var wrongGroup = await ArmedAsync(s, "martial-firearms");
        Assert.DoesNotContain(wrongGroup.Combat.Attacks.Single(a => a.Name == "Trabuco de bruma").AttackBreakdown.Parts, p => p.Source == "proficiency");
    }

    [Fact]
    public async Task Exotic_shields_and_unknown_weapon_categories_are_rejected()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed(Build(), "vacio-malo-h07");
        pack["items"]![0]!["weapon"]!["category"] = "legendaria";
        pack["items"]![3]!["armor"]!["category"] = "shield";

        var errors = await ImportErrorsAsync(admin, pack);

        Assert.Contains(errors, e => e.StartsWith("items[0].weapon.category:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("items[3].armor.exotic:", StringComparison.Ordinal));
    }

    [Fact]
    public async Task Multiclass_prerequisites_accept_alternatives_and_proficiencies_grow_with_the_class()
    {
        var s = await ScenarioAsync();
        var herald = I("heraldo");
        var detail = await GetAsync<ClassDetailDto>(s.Dm.Client, $"{CatalogUrl}/classes/{herald}");
        Assert.Equal("Strength 13 or Dexterity 13 and Charisma 13", detail.Multiclassing!.PrerequisitesText);
        Assert.Equal(2, detail.Multiclassing.AnyOf.Count);

        var weak = await DraftAsync(s, "fighter", 2, new { str = 15, dex = 10, con = 12, @int = 10, wis = 10, cha = 12 });
        await GrantAsync(s, weak.Id);
        var weakPlan = await PlanAsync(s.Player, weak.Id);
        var refused = weakPlan.Classes.Single(c => c.ClassIndex == herald);
        Assert.False(refused.Allowed);
        Assert.Contains("Charisma 13", refused.Reason, StringComparison.Ordinal);

        var hero = await DraftAsync(s, "fighter", 1, new { str = 10, dex = 14, con = 12, @int = 10, wis = 10, cha = 13 });
        for (var level = 1; level <= 3; level++)
        {
            await GrantAsync(s, hero.Id);
            var plan = await PlanAsync(s.Player, hero.Id, herald);
            var option = plan.Classes.Single(c => c.ClassIndex == herald);
            Assert.True(option.Allowed, option.Reason);
            hero = await ApplyAsync(s.Player, hero.Id, new { classIndex = herald, hitPointsRolled = 5, choices = Answers(plan, hero) });
            var armor = hero.Proficiencies.Where(p => p.Type == "Armor").Select(p => p.Key).ToList();
            Assert.Contains("medium-armor", armor);
            Assert.Equal(level >= 2, armor.Contains("heavy-armor"));
            Assert.Equal(level >= 3, armor.Contains("exotic-armor"));
        }
    }

    [Fact]
    public async Task Multiclass_alternatives_and_level_proficiencies_are_validated()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed(Build(), "vacio-malo-h05");
        var multiclassing = pack["classes"]![0]!["multiclassing"]!;
        multiclassing["prerequisites"]!["anyOf"] = new JsonArray(new JsonObject { ["suerte"] = 13 });
        multiclassing["proficienciesByLevel"]!["1"] = new JsonObject { ["armor"] = new JsonArray("heavy") };

        var errors = await ImportErrorsAsync(admin, pack);

        Assert.Contains(errors, e => e.StartsWith("classes[0].multiclassing.prerequisites.anyOf:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[0].multiclassing.proficienciesByLevel.1:", StringComparison.Ordinal));
    }

    [Fact]
    public async Task Option_prerequisites_check_options_subclasses_class_features_alternatives_level_and_size()
    {
        var s = await ScenarioAsync();
        var keeper = I("guardian");
        var hero = await DraftAsync(s, keeper, 1, new { str = 14, dex = 12, con = 14, @int = 10, wis = 14, cha = 8 });
        await GrantAsync(s, hero.Id);

        var plan = await PlanAsync(s.Player, hero.Id, keeper);
        var signals = plan.Choices.Single(c => c.Key == "senales").Options.ToDictionary(o => o.Index);

        Assert.True(signals[I("senal-basica")].Eligible);
        Assert.Equal("Requires Señal básica; you do not have it.", signals[I("senal-doble")].Reason);
        Assert.Equal("Señal básica", signals[I("senal-doble")].PrerequisitesText);
        Assert.Equal("Requires the subclass Orden del Yunque.", signals[I("faro-del-yunque")].Reason);
        Assert.Equal("Requires the Spellcasting feature.", signals[I("luz-arcana")].Reason);
        Assert.True(signals[I("destello")].Eligible);
        Assert.Equal("Requires character level 5; you have 2.", signals[I("veterano")].Reason);
        Assert.Equal("Requires 15 in your spellcasting ability; you cast no spells.", signals[I("foco-firme")].Reason);
        Assert.True(signals[I("farolillo")].Eligible);
        Assert.Equal("Requires a level of Heraldo de bruma.", signals[I("del-heraldo")].Reason);

        var refused = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/level-up", new
        {
            classIndex = keeper,
            hitPointsRolled = 6,
            choices = new[] { new { key = "senales", selected = new[] { I("senal-doble") } } },
        });
        Assert.Equal(HttpStatusCode.BadRequest, refused.StatusCode);
        hero = await ApplyAsync(s.Player, hero.Id, new { classIndex = keeper, hitPointsRolled = 6, choices = new[] { new { key = "senales", selected = new[] { I("senal-basica") } } } });

        await GrantAsync(s, hero.Id);
        var third = await PlanAsync(s.Player, hero.Id, keeper);
        var orders = third.Choices.Single(c => c.Kind == "Subclass").Options.ToDictionary(o => o.Index);
        Assert.True(orders[I("orden-llama")].Eligible);
        Assert.False(orders[I("orden-yunque")].Eligible);
        Assert.Equal("Requires Strength 15; you have 14.", orders[I("orden-yunque")].Reason);
        Assert.Equal("Strength 15", orders[I("orden-yunque")].PrerequisitesText);
        var detail = await GetAsync<ClassDetailDto>(s.Dm.Client, $"{CatalogUrl}/classes/{keeper}");
        Assert.Equal("Strength 15", detail.Subclasses.Single(x => x.Index == I("orden-yunque")).PrerequisitesText);
    }

    [Fact]
    public async Task Option_prerequisites_reject_unknown_references_and_nested_alternatives()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed(Build(), "vacio-malo-h08");
        var options = pack["optionSets"]![0]!["options"]!.AsArray();
        options[1]!["prerequisites"] = new JsonObject { ["options"] = new JsonArray("vacio-malo-h08-no-existe") };
        options[2]!["prerequisites"] = new JsonObject { ["subclasses"] = new JsonArray("vacio-malo-h08-tampoco") };
        options[3]!["prerequisites"] = new JsonObject { ["classFeature"] = "magiaRara" };
        options[4]!["prerequisites"] = new JsonObject
        {
            ["anyOf"] = new JsonArray(new JsonObject { ["anyOf"] = new JsonArray() }, new JsonObject { ["characterLevel"] = 3 }),
        };
        options[7]!["prerequisites"] = new JsonObject { ["sizes"] = new JsonArray("colosal") };
        options[8]!["prerequisites"] = new JsonObject { ["classes"] = new JsonArray("vacio-malo-h08-sin-clase") };
        pack["classes"]![1]!["subclasses"]![1]!["prerequisites"] = new JsonObject { ["characterLevel"] = 30 };

        var errors = await ImportErrorsAsync(admin, pack);
        var all = string.Join("\n", errors);

        Assert.True(errors.Any(e => e.StartsWith("optionSets[0].options[1].prerequisites.options[0]:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("optionSets[0].options[2].prerequisites.subclasses[0]:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("optionSets[0].options[3].prerequisites.classFeature:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("optionSets[0].options[4].prerequisites.anyOf[0].anyOf:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("optionSets[0].options[7].prerequisites.sizes[0]:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("optionSets[0].options[8].prerequisites.classes[0]:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("classes[1].subclasses[1].prerequisites.characterLevel:", StringComparison.Ordinal)), all);
    }
}
