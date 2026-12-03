using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed partial class OriginGroupsPackTests
{
    [Fact]
    public async Task A_background_skill_the_race_also_gives_asks_for_another_whatever_the_order_and_keeps_it()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, null, I("vigia"), []);
        await PatchAsync(s.Player, hero, new { raceIndex = I("mestizo"), proficiencies = Array.Empty<object>() });

        var plan = await OriginAsync(s.Player, hero);
        var instead = Assert.Single(plan.Choices, c => c.Key == "background.skills.guardia.instead");
        Assert.Equal((1, 1), (instead.Choose, instead.Required));
        Assert.Contains("Perception", instead.Name, StringComparison.Ordinal);

        var answer = new { key = "background.skills.guardia.instead", selected = new[] { "arcana" } };
        var saved = await SaveAsync(s.Player, hero, answer);
        Assert.True(saved.StatusCode == HttpStatusCode.OK, await saved.Content.ReadAsStringAsync());
        for (var i = 0; i < 3; i++)
        {
            await PatchAsync(s.Player, hero, new { proficiencies = new[] { new { type = "Skill", key = "athletics", expertise = false, source = "Class" } } });
            var again = await SaveAsync(s.Player, hero, answer);
            Assert.True(again.StatusCode == HttpStatusCode.OK, await again.Content.ReadAsStringAsync());
        }

        var after = await OriginAsync(s.Player, hero);
        var kept = Assert.Single(after.Choices, c => c.Key == "background.skills.guardia.instead");
        Assert.Equal((1, "arcana"), (kept.Choose, Assert.Single(kept.Selected).Index));
        var detail = await s.Player.GetCharacterAsync(hero);
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Skill", Key: "arcana", Source: "Background" });
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Skill", Key: "survival", Source: "Background" });
    }

    [Fact]
    public async Task Answers_to_a_choice_with_nothing_to_choose_or_to_a_replacement_no_longer_asked_never_block()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, I("mestizo"), I("contable"), []);
        var plan = await OriginAsync(s.Player, hero);
        Assert.DoesNotContain(plan.Choices, c => c.Key.EndsWith(".instead", StringComparison.Ordinal));
        Assert.Equal(0, Assert.Single(plan.Choices, c => c.Key == "background.skills.contabilidad").Choose);

        var saved = await SaveAsync(s.Player, hero,
            new { key = "background.skills.contabilidad", selected = new[] { "arcana" } },
            new { key = "background.skills.contabilidad.instead", selected = new[] { "history" } },
            new { key = "background.skills.trato", selected = new[] { "persuasion", "deception" } });
        Assert.True(saved.StatusCode == HttpStatusCode.OK, await saved.Content.ReadAsStringAsync());
        var after = (await saved.Content.ReadFromJsonAsync<OriginChoicesDto>())!;
        Assert.DoesNotContain(after.Choices, c => c.Key.EndsWith(".instead", StringComparison.Ordinal));
        var detail = await s.Player.GetCharacterAsync(hero);
        Assert.DoesNotContain(detail.Proficiencies, p => p.Key is "arcana" or "history");
    }

    private static async Task PatchAsync(SignedInUser actor, Guid id, object patch)
    {
        var response = await actor.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", patch);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
    }
}
