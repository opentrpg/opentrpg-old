using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.LevelUp;

[Collection(CatalogCollection.Name)]
public partial class LevelUpEndpointsTests(CatalogApiFactory factory)
{
    private static readonly object FighterScores = new { str = 16, dex = 12, con = 14, @int = 10, wis = 10, cha = 10 };

    [Fact]
    public async Task Fighter_1_to_2_has_no_choices_and_gains_action_surge_and_the_rolled_hit_points()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveAsync(s, "fighter", 1, FighterScores);

        var plan = await PlanAsync(s.Player, hero.Id);

        Assert.Equal((1, 2, "fighter", 2, 10, 2), (plan.CurrentLevel, plan.TargetLevel, plan.ClassIndex, plan.ClassLevel, plan.HitDie, plan.ConModifier));
        Assert.Empty(plan.Choices);
        Assert.Contains(plan.AutomaticFeatures, f => f.Feature.Name.StartsWith("Action Surge", StringComparison.Ordinal) && f.SubclassIndex is null);
        Assert.Null(plan.Spellcasting);

        var after = await ApplyAsync(s.Player, hero.Id, new { classIndex = "fighter", hitPointsRolled = 7, choices = Array.Empty<object>() });

        Assert.Equal(2, after.Classes.Single().Level);
        Assert.Null(after.PendingLevelUpTo);
        Assert.Equal(12 + 7 + 2, after.Sheet.HitPointsMax);
        Assert.Equal(after.Sheet.HitPointsMax, after.HitPointsCurrent);
        Assert.Contains("rolls 7", after.Sheet.Breakdowns["hitPointsMax"].Parts[0].Label);
        Assert.Contains(after.Combat.Resources, r => r.Key == "action-surge");
        Assert.Equal([("fighting-style", 1)], after.Choices.Select(c => (c.Key, c.Level)));
    }

    [Fact]
    public async Task Fighter_2_to_3_asks_for_the_subclass()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveAsync(s, "fighter", 2, FighterScores);

        var plan = await PlanAsync(s.Player, hero.Id);

        var subclass = Assert.Single(plan.Choices);
        Assert.Equal(("subclass", "Subclass", 1, 1), (subclass.Key, subclass.Kind, subclass.Choose, subclass.Required));
        Assert.Contains(subclass.Options, o => o.Index == "champion");
        Assert.Contains(plan.AutomaticFeatures, f => f.SubclassIndex == "champion");

        var missing = await PostAsync(s.Player, hero.Id, new { classIndex = "fighter", hitPointsRolled = 5, choices = Array.Empty<object>() });
        Assert.Equal(HttpStatusCode.BadRequest, missing.StatusCode);

        var after = await ApplyAsync(s.Player, hero.Id, new
        {
            classIndex = "fighter",
            hitPointsRolled = 5,
            choices = new object[] { new { key = "subclass", selected = new[] { "champion" } } },
        });

        Assert.Equal(("champion", 3), (after.Classes.Single().SubclassIndex, after.Classes.Single().Level));
        var choice = Assert.Single(after.Choices, c => c.Level > 1);
        Assert.Equal(("subclass", 3, "Champion"), (choice.Key, choice.Level, choice.Selected.Single().Name));
    }

    [Fact]
    public async Task Fighter_3_to_4_offers_an_improvement_or_a_feat_and_rejects_a_feat_without_its_prerequisite()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveAsync(s, "fighter", 3, new { str = 12, dex = 16, con = 14, @int = 10, wis = 10, cha = 10 }, subclass: "champion");

        var plan = await PlanAsync(s.Player, hero.Id);

        var asi = Assert.Single(plan.Choices);
        Assert.Equal(("asi", "AsiOrFeat", 1), (asi.Key, asi.Kind, asi.Required));
        var grappler = Assert.Single(asi.Options, o => o.Index == "grappler");
        Assert.False(grappler.Eligible);
        Assert.Equal("Requires Strength 13; you have 12.", grappler.Reason);

        var feat = await PostAsync(s.Player, hero.Id, new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[] { new { key = "asi", selected = new { feat = "grappler" } } },
        });
        Assert.Equal(HttpStatusCode.BadRequest, feat.StatusCode);
        var tooMuch = await PostAsync(s.Player, hero.Id, new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[] { new { key = "asi", selected = new { asi = new { str = 2, dex = 1 } } } },
        });
        Assert.Equal(HttpStatusCode.BadRequest, tooMuch.StatusCode);

        var after = await ApplyAsync(s.Player, hero.Id, new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[] { new { key = "asi", selected = new { asi = new { str = 1, dex = 1 } } } },
        });

        Assert.Equal((13, 17), (after.Sheet.Abilities["str"].Score, after.Sheet.Abilities["dex"].Score));
        Assert.Contains(after.Sheet.Breakdowns["ability.str"].Parts, p => p is { Source: "feature", Label: "Ability Score Improvement (level 4)", Value: 1 });
        var choice = Assert.Single(after.Choices, c => c.Level > 1);
        Assert.Equal(1, choice.Asi!["dex"]);
    }

    private static string Url(Guid id) => $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up";

    private static async Task<CharacterDetailDto> ActiveAsync(
        CampaignScenario s,
        string classIndex,
        int level,
        object scores,
        string? subclass = null,
        string[]? skills = null,
        bool grant = true)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, classIndex);
        await PatchSheetAsync(s.Player, character.Id, new
        {
            classes = new[] { new { classIndex, subclassIndex = subclass, level } },
            baseAbilities = scores,
            applyRacialBonuses = false,
            proficiencies = (skills ?? []).Select(key => new { type = "Skill", key, expertise = false }).ToArray(),
        });
        var activate = await s.Dm.ActivateAsync(character.Id);
        Assert.Equal(HttpStatusCode.OK, activate.StatusCode);
        if (grant)
        {
            var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { character.Id } });
            Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
        }

        return await s.Player.GetCharacterAsync(character.Id);
    }

    private static async Task PatchSheetAsync(SignedInUser actor, Guid id, object patch)
    {
        var response = await actor.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", patch);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    private static async Task<LevelUpPlanDto> PlanAsync(SignedInUser actor, Guid id, string? classIndex = null)
    {
        var response = await actor.Client.GetAsync(classIndex is null ? Url(id) : $"{Url(id)}?classIndex={classIndex}");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<LevelUpPlanDto>())!;
    }

    private static Task<HttpResponseMessage> PostAsync(SignedInUser actor, Guid id, object body) =>
        actor.Client.PostAsJsonAsync(Url(id), body);

    private static async Task<CharacterDetailDto> ApplyAsync(SignedInUser actor, Guid id, object body)
    {
        var response = await PostAsync(actor, id, body);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
