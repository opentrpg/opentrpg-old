using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class OriginGroupsPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public sealed partial class OriginGroupsPackTests(OriginGroupsPackApiFactory factory) : IClassFixture<OriginGroupsPackApiFactory>
{
    [Fact]
    public async Task A_background_gives_a_fixed_tool_and_a_tool_picked_from_an_item_subcategory()
    {
        var s = await ScenarioAsync();
        var smuggler = Assert.Single(await GetAsync<List<BackgroundDto>>(s.Player, "/api/v1/systems/dnd5e/catalog/backgrounds"), b => b.Index == I("contrabandista"));
        Assert.Equal(["kit", "juego"], smuggler.Choices!.Tools.Select(g => g.Key));
        Assert.Equal(("Tool", "Gaming Sets"), (smuggler.Choices.Tools[1].FromCategory!.Category, smuggler.Choices.Tools[1].FromCategory!.Subcategory));

        var hero = await DraftAsync(s, null, I("contrabandista"), []);
        var plan = await OriginAsync(s.Player, hero);
        var kit = Assert.Single(plan.Choices, c => c.Key == "background.tools.kit");
        Assert.Equal((0, 0, "Herramientas del oficio", "thieves-tools", "Thieves' Tools"), (kit.Choose, kit.Required, kit.Label, Assert.Single(kit.Fixed).Index, kit.Fixed[0].Name));
        var game = Assert.Single(plan.Choices, c => c.Key == "background.tools.juego");
        Assert.Equal((1, 1, false), (game.Choose, game.Required, game.FreeText));
        Assert.Equal(2, game.Options.Count);
        Assert.All(game.Options, o => Assert.NotNull(o.ItemId));

        var saved = await SaveAsync(s.Player, hero, new { key = "background.tools.juego", selected = new[] { game.Options[0].Index } });
        Assert.True(saved.StatusCode == HttpStatusCode.OK, await saved.Content.ReadAsStringAsync());
        var detail = await s.Player.GetCharacterAsync(hero);
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Tool", Key: "thieves-tools", Source: "Background" });
        Assert.Contains(detail.Proficiencies, p => p.Type == "Tool" && p.Key == game.Options[0].Index);
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Skill", Key: "stealth", Source: "Background" });
        Assert.DoesNotContain(detail.Choices, c => c.Key.StartsWith("background.grant.", StringComparison.Ordinal));
    }

    [Fact]
    public async Task Groups_exclude_what_another_group_gives_and_a_held_fixed_entry_asks_for_another()
    {
        var s = await ScenarioAsync();
        var hero = await DraftAsync(s, I("mestizo"), I("contable"), [new { type = "Skill", key = "investigation", expertise = false, source = "Class" }]);
        var plan = await OriginAsync(s.Player, hero);
        var trade = Assert.Single(plan.Choices, c => c.Key == "background.skills.trato");
        Assert.Equal(("Trato", 2), (trade.Label, trade.Required));
        Assert.False(Assert.Single(trade.Options, o => o.Index == "perception").Eligible);
        var instead = Assert.Single(plan.Choices, c => c.Key == "background.skills.contabilidad.instead");
        Assert.Equal(("Skill", 1, 1), (instead.Kind, instead.Choose, instead.Required));
        Assert.False(Assert.Single(instead.Options, o => o.Index == "investigation").Eligible);
        Assert.Contains("Investigation", instead.Name, StringComparison.Ordinal);
        Assert.False(plan.Complete);

        var granted = await SaveAsync(s.Player, hero, new { key = "background.skills.trato", selected = new[] { "persuasion", "perception" } });
        Assert.Equal(HttpStatusCode.BadRequest, granted.StatusCode);
        var twice = await SaveAsync(s.Player, hero,
            new { key = "background.skills.trato", selected = new[] { "persuasion", "deception" } },
            new { key = "background.skills.contabilidad.instead", selected = new[] { "deception" } });
        Assert.Equal(HttpStatusCode.BadRequest, twice.StatusCode);

        var saved = await SaveAsync(s.Player, hero,
            new { key = "background.skills.trato", selected = new[] { "persuasion", "deception" } },
            new { key = "background.skills.contabilidad.instead", selected = new[] { "arcana" } });
        Assert.True(saved.StatusCode == HttpStatusCode.OK, await saved.Content.ReadAsStringAsync());
        var after = (await saved.Content.ReadFromJsonAsync<OriginChoicesDto>())!;
        Assert.All(after.Choices.Where(c => c.Source != OriginChoicesPlanner.ClassSource), c => Assert.True(c.Selected.Count >= c.Required, c.Key));
        var detail = await s.Player.GetCharacterAsync(hero);
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Skill", Key: "arcana", Source: "Background" });
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Skill", Key: "perception", Source: "Race" });
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Language", Key: "Elvish", Source: "Race" });
    }

    private async Task<Guid> DraftAsync(CampaignScenario s, string? race, string background, object[] proficiencies)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            raceIndex = race,
            backgroundIndex = background,
            classes = new[] { new { classIndex = "fighter", level = 1 } },
            baseAbilities = new { str = 15, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 },
            proficiencies,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return character.Id;
    }

    private static Task<HttpResponseMessage> SaveAsync(SignedInUser actor, Guid id, params object[] choices) =>
        actor.Client.PutAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/origin-choices", new { choices });

    private static Task<OriginChoicesDto> OriginAsync(SignedInUser actor, Guid id) =>
        GetAsync<OriginChoicesDto>(actor, $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/origin-choices");

    private static async Task<T> GetAsync<T>(SignedInUser actor, string url)
    {
        var response = await actor.Client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }
}
