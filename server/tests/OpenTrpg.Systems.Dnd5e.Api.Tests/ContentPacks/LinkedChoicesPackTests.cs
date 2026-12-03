using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed partial class LinkedChoicesPackTests
{
    [Fact]
    public async Task A_feat_grants_the_saving_throw_of_the_ability_it_raises_and_follows_a_retraining()
    {
        var s = await ScenarioAsync();
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 3, Scores, subclass: "champion");
        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        var plan = await ContentPackCreationTests.PlanAsync(s.Player, hero.Id, "fighter");
        var save = Assert.Single(plan.Choices, c => c.Key == $"{I("dote-tenaz")}/salvacion");
        Assert.Equal((0, "asi", "same", "asi", I("dote-tenaz")), (save.Required, save.LinkedTo!.ChoiceKey, save.LinkedTo.Rule, save.Requires!.ChoiceKey, save.Requires.Index));
        Assert.Null(save.Warning);

        var feat = new { key = "asi", selected = new { feat = I("dote-tenaz"), ability = "wis" } };
        var answered = await LevelUpAsync(s.Player, hero.Id, feat, new { key = save.Key, selected = new[] { "wis" } });
        Assert.Equal(HttpStatusCode.BadRequest, answered.StatusCode);

        var leveled = await LevelUpOkAsync(s.Player, hero.Id, feat);
        Assert.Contains(leveled.Proficiencies, p => p is { Type: "SavingThrow", Key: "wis" });
        Assert.Equal(11, leveled.Sheet.Abilities["wis"].Score);

        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/retraining";
        var retrain = Assert.Single((await s.Dm.Client.GetFromJsonAsync<RetrainingDto>(url))!.Choices);
        Assert.Equal("Level 4 of Fighter", retrain.Label);
        Assert.Contains(retrain.Feats, f => f.Index == I("dote-tenaz") && f.Eligible);
        var direct = await s.Dm.Client.PostAsJsonAsync(url, new { choiceId = retrain.ChoiceId, feat = I("dote-tenaz"), ability = "int" });
        Assert.True(direct.StatusCode == HttpStatusCode.OK, await direct.Content.ReadAsStringAsync());

        var after = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Contains(after.Proficiencies, p => p is { Type: "SavingThrow", Key: "int" });
        Assert.DoesNotContain(after.Proficiencies, p => p is { Type: "SavingThrow", Key: "wis" });
        Assert.Equal(("int", "Intelligence"), (Assert.Single(after.Choices, c => c.Key == save.Key).Selected.Single().Index, after.Choices.Single(c => c.Key == save.Key).Selected[0].Name));
    }

    [Fact]
    public async Task A_choice_within_another_offers_the_options_under_its_answer_and_is_flagged_when_that_answer_changes()
    {
        var s = await ScenarioAsync();
        var hero = await ContentPackCreationTests.DraftAsync(s, "fighter", 1, Scores);
        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        var plan = await ContentPackCreationTests.PlanAsync(s.Player, hero.Id, "fighter");
        var style = Assert.Single(plan.Choices, c => c.Key == Guild("estilo"));
        Assert.Equal((Guild("escuela"), "within"), (style.LinkedTo!.ChoiceKey, style.LinkedTo.Rule));
        Assert.Equal(I("escuela-ceniza"), Assert.Single(style.Options, o => o.Index == I("estilo-brasa")).Parent);
        Assert.Null(Assert.Single(plan.Choices, c => c.Key == Guild("escuela")).LinkedTo);

        var guild = new { key = "gremio", selected = new[] { I("gremio-marea") } };
        var school = new { key = Guild("escuela"), selected = new[] { I("escuela-marea") } };
        var outside = await LevelUpAsync(s.Player, hero.Id, guild, school, new { key = Guild("estilo"), selected = new[] { I("estilo-brasa") } });
        Assert.Equal(HttpStatusCode.BadRequest, outside.StatusCode);
        var leveled = await LevelUpOkAsync(s.Player, hero.Id, guild, school, new { key = Guild("estilo"), selected = new[] { I("estilo-ola") } });
        Assert.Empty(leveled.InvalidChoices);

        await ContentPackCreationTests.GrantAsync(s, hero.Id);
        s.Player.Client.DefaultRequestHeaders.AcceptLanguage.ParseAdd("es");
        var spanish = await ContentPackCreationTests.PlanAsync(s.Player, hero.Id, "fighter");
        Assert.Equal("Hermandad", Assert.Single(spanish.Choices, c => c.Key == "gremio" && c.Choose == 0).Name);
        s.Player.Client.DefaultRequestHeaders.AcceptLanguage.Clear();
        var changed = await LevelUpOkAsync(s.Player, hero.Id,
            new { key = "subclass", selected = new[] { "champion" } },
            new { key = Guild("escuela"), selected = new[] { I("escuela-ceniza") }, replaced = new[] { I("escuela-marea") } });
        var invalid = Assert.Single(changed.InvalidChoices);
        Assert.Equal((I("estilo-ola"), "linked-choice-changed", Guild("estilo")), (invalid.Item.Index, invalid.Code, invalid.Key));

        var invalidUrl = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/invalid-choices";
        var replacement = Assert.Single((await s.Player.Client.GetFromJsonAsync<InvalidChoicesDto>(invalidUrl))!.Choices);
        Assert.Equal([I("estilo-brasa"), I("estilo-humo")], replacement.Options.Select(o => o.Index).Order());
        var replaced = await s.Player.Client.PostAsJsonAsync(invalidUrl, new { choices = new[] { new { key = invalid.ReplaceKey, selected = new[] { I("estilo-humo") } } } });
        Assert.True(replaced.StatusCode == HttpStatusCode.OK, await replaced.Content.ReadAsStringAsync());
        Assert.Empty((await replaced.Content.ReadFromJsonAsync<CharacterDetailDto>())!.InvalidChoices);
    }
}
