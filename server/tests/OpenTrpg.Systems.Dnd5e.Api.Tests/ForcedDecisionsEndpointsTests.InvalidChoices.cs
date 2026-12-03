using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public partial class ForcedDecisionsEndpointsTests
{
    [Fact]
    public async Task A_feat_whose_prerequisite_is_lost_is_marked_and_must_be_replaced()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveAsync(s, "fighter", 3, new { str = 13, dex = 14, con = 14, @int = 10, wis = 10, cha = 10 }, subclass: "champion", grant: true);
        var level4 = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/level-up", new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[] { new { key = "asi", selected = new { feat = "grappler" } } },
        });
        Assert.True(level4.StatusCode == HttpStatusCode.OK, await level4.Content.ReadAsStringAsync());
        var withFeat = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Empty(withFeat.InvalidChoices);
        var taken = Assert.Single(withFeat.Feats);
        Assert.Equal(("grappler", "Grappler", 4, "fighter"), (taken.Index, taken.Name, taken.Level, taken.ClassIndex));
        Assert.NotEmpty(taken.Description);
        Assert.Contains("Strength 13", taken.PrerequisitesText);

        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new { baseAbilities = new { str = 10, dex = 14, con = 14, @int = 10, wis = 10, cha = 10 } });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);

        var detail = await s.Player.GetCharacterAsync(hero.Id);
        var invalid = Assert.Single(detail.InvalidChoices);
        Assert.Equal(("replace.grappler", "fighter", "asi", "feats"), (invalid.ReplaceKey, invalid.ClassIndex, invalid.Key, invalid.SetId));
        Assert.Contains("Strength 13", invalid.Reason);

        var forced = await s.Player.Client.GetFromJsonAsync<InvalidChoicesDto>($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/invalid-choices");
        var replacement = Assert.Single(forced!.Choices);
        Assert.Equal(("replace.grappler", "AsiOrFeat", true), (replacement.Key, replacement.Kind, replacement.Replaces));
        Assert.Equal("grappler", Assert.Single(replacement.Known).Index);

        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { hero.Id } })).StatusCode);
        var plan = await s.Player.Client.GetFromJsonAsync<LevelUpPlanDto>($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/level-up");
        Assert.Contains(plan!.Choices, c => c.Key == "replace.grappler");

        var replaced = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/invalid-choices", new { choices = Array.Empty<object>() });
        Assert.True(replaced.StatusCode == HttpStatusCode.OK, await replaced.Content.ReadAsStringAsync());
        var after = (await replaced.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Empty(after.InvalidChoices);
        Assert.Contains(after.Choices, c => c.Replaced.Any(r => r.Index == "grappler"));
        Assert.Equal(HttpStatusCode.Conflict, (await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/invalid-choices", new { choices = Array.Empty<object>() })).StatusCode);
    }

    [Fact]
    public async Task A_feat_or_improvement_already_chosen_can_be_changed_with_the_dm_approval()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await ActiveAsync(s, "fighter", 3, new { str = 13, dex = 14, con = 14, @int = 10, wis = 10, cha = 10 }, subclass: "champion", grant: true);
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/retraining";
        var level4 = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/level-up", new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[] { new { key = "asi", selected = new { feat = "grappler" } } },
        });
        Assert.True(level4.StatusCode == HttpStatusCode.OK, await level4.Content.ReadAsStringAsync());

        var plan = (await s.Player.Client.GetFromJsonAsync<RetrainingDto>(url))!;
        var choice = Assert.Single(plan.Choices);
        Assert.Equal(("fighter", 4, "grappler", 13), (choice.ClassIndex, choice.Level, choice.Feat?.Index, choice.AbilityScores["str"]));
        Assert.Contains(choice.Feats, f => f.Index == "grappler" && f.Eligible);

        var wrong = await s.Player.Client.PostAsJsonAsync(url, new { choiceId = choice.ChoiceId, asi = new { str = 3 } });
        Assert.Equal(HttpStatusCode.BadRequest, wrong.StatusCode);

        var asked = await s.Player.Client.PostAsJsonAsync(url, new { choiceId = choice.ChoiceId, asi = new { str = 1, dex = 1 } });
        Assert.True(asked.StatusCode == HttpStatusCode.Accepted, await asked.Content.ReadAsStringAsync());
        var request = (await asked.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
        Assert.Equal("RetrainChoice", request.Type);
        Assert.Equal(13, (await s.Player.GetCharacterAsync(hero.Id)).Sheet.Abilities["str"].Score);

        await s.Dm.ApproveAsync(request.Id);
        var changed = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Empty(changed.Feats);
        Assert.Equal((14, 15), (changed.Sheet.Abilities["str"].Score, changed.Sheet.Abilities["dex"].Score));

        var again = (await s.Dm.Client.GetFromJsonAsync<RetrainingDto>(url))!.Choices.Single();
        var direct = await s.Dm.Client.PostAsJsonAsync(url, new { choiceId = again.ChoiceId, feat = "grappler" });
        Assert.True(direct.StatusCode == HttpStatusCode.OK, await direct.Content.ReadAsStringAsync());
        var back = (await direct.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal("grappler", Assert.Single(back.Feats).Index);
        Assert.Equal(13, back.Sheet.Abilities["str"].Score);
    }
}
