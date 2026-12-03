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

public partial class ContentPackCreationTests
{
    [Fact]
    public async Task A_set_choice_may_reuse_options_of_other_sets()
    {
        var s = await ScenarioAsync();
        var herald = I("heraldo");
        var hero = await DraftAsync(s, herald, 1, new { str = 14, dex = 12, con = 14, @int = 10, wis = 10, cha = 14 });
        await GrantAsync(s, hero.Id);

        var tactics = (await PlanAsync(s.Player, hero.Id, herald)).Choices.Single(c => c.Key == "tacticas");
        Assert.Equivalent(new[] { I("tactica-niebla"), "fighting-style-defense", I("senal-basica") }, tactics.Options.Select(o => o.Index).ToArray());
        Assert.Equal("fighting-styles", tactics.Options.Single(o => o.Index == "fighting-style-defense").SetId);

        hero = await ApplyAsync(s.Player, hero.Id, new { classIndex = herald, hitPointsRolled = 6, choices = new[] { new { key = "tacticas", selected = new[] { "fighting-style-defense" } } } });

        Assert.Contains(hero.Classes, c => c.ClassIndex == herald && c.Level == 2);
        var picked = hero.Choices.Single(c => c.Key == "tacticas");
        Assert.Equal("fighting-style-defense", Assert.Single(picked.Selected).Index);
    }

    [Fact]
    public async Task An_ability_improvement_may_take_an_option_of_another_set()
    {
        var s = await ScenarioAsync();
        var keeper = I("guardian");
        var hero = await DraftAsync(s, keeper, 3, new { str = 14, dex = 12, con = 14, @int = 10, wis = 14, cha = 8 }, I("orden-llama"));
        await GrantAsync(s, hero.Id);

        var plan = await PlanAsync(s.Player, hero.Id, keeper);
        var asi = plan.Choices.Single(c => c.Key == "asi");
        Assert.Equal("AsiOrFeat", asi.Kind);
        Assert.Equal([I("senales")], asi.AlsoFrom);
        Assert.Contains(asi.Options, o => o.Index == I("senal-basica") && o.SetId == I("senales") && o.Eligible);
        Assert.Contains(asi.Options, o => o.SetId == "feats");

        hero = await ApplyAsync(s.Player, hero.Id, new { classIndex = keeper, hitPointsRolled = 6, choices = new[] { new { key = "asi", selected = (object)new { feat = I("senal-basica") } } } });

        await GrantAsync(s, hero.Id);
        var fifth = await PlanAsync(s.Player, hero.Id, keeper);
        var signals = fifth.Choices.Single(c => c.Key == "senales-5").Options;
        Assert.DoesNotContain(signals, o => o.Index == I("senal-basica"));
        Assert.True(signals.Single(o => o.Index == I("senal-doble")).Eligible);
    }

    [Fact]
    public async Task Also_from_is_only_accepted_by_improvements_and_set_choices()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed(Build(), "vacio-malo-h10");
        var choices = pack["classes"]![1]!["levelChoices"]!.AsArray();
        choices[0]!["kind"] = "Skill";
        choices[0]!["setId"] = null;
        choices[0]!["alsoFrom"] = new JsonArray("vacio-malo-h10-senales");
        choices[3]!["alsoFrom"] = new JsonArray("vacio-malo-h10-no-existe");
        pack["classes"]![0]!["levelChoices"]![0]!["from"] = new JsonArray("vacio-malo-h10-ninguna");

        var errors = await ImportErrorsAsync(admin, pack);
        var all = string.Join("\n", errors);

        Assert.True(errors.Any(e => e.StartsWith("classes[1].levelChoices[0].alsoFrom:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("classes[1].levelChoices[3].alsoFrom[0]:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("classes[0].levelChoices[0].from[0]:", StringComparison.Ordinal)), all);
    }

    [Fact]
    public async Task Subclass_levels_and_options_grant_options_without_spending_a_choice()
    {
        var s = await ScenarioAsync();
        var keeper = I("guardian");
        var hero = await DraftAsync(s, keeper, 1, new { str = 14, dex = 12, con = 14, @int = 10, wis = 14, cha = 8 });
        var choose = new Dictionary<string, string> { ["senales"] = I("senal-basica"), ["senales-5"] = I("senal-doble") };
        object? Pick(LevelUpChoiceDto choice) =>
            choice.Kind == "Subclass" ? new { key = choice.Key, selected = new[] { I("orden-llama") } }
            : choose.TryGetValue(choice.Key, out var index) ? new { key = choice.Key, selected = new[] { index } }
            : null;

        for (var level = 2; level <= 5; level++)
        {
            await GrantAsync(s, hero.Id);
            var plan = await PlanAsync(s.Player, hero.Id, keeper);
            if (level == 4)
            {
                Assert.DoesNotContain(plan.Choices.Single(c => c.Key == "asi").Options, o => o.Index == I("farolillo"));
            }

            hero = await ApplyAsync(s.Player, hero.Id, new { classIndex = keeper, hitPointsRolled = 6, choices = Answers(plan, hero, Pick) });
            var granted = hero.Choices.Where(c => c.Key == "granted").SelectMany(c => c.Selected).Select(i => i.Index).ToList();
            Assert.Equal(level >= 3, granted.Contains(I("farolillo")));
            Assert.Equal(level >= 5, granted.Contains(I("destello")));
        }

        Assert.Empty(hero.InvalidChoices);
    }

    [Fact]
    public async Task Races_cannot_grant_options()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed(Build(), "vacio-malo-h11");
        pack["races"] = new JsonArray(new JsonObject
        {
            ["index"] = "vacio-malo-h11-sombra",
            ["name"] = "Sombra",
            ["speed"] = 30,
            ["size"] = "Medium",
            ["grants"] = new JsonObject { ["options"] = new JsonArray("vacio-malo-h11-farolillo") },
        });
        pack["optionSets"]![0]!["options"]![0]!["grants"] = new JsonObject { ["options"] = new JsonArray("vacio-malo-h11-no-existe") };

        var errors = await ImportErrorsAsync(admin, pack);
        var all = string.Join("\n", errors);

        Assert.True(errors.Any(e => e.StartsWith("races[0].grants.options[0]:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("optionSets[0].options[0].grants.options[0]:", StringComparison.Ordinal)), all);
    }
}
