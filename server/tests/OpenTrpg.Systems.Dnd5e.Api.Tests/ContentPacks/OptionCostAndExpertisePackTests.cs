using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class OptionCostPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class OptionCostAndExpertisePackTests(OptionCostPackApiFactory factory) : IClassFixture<OptionCostPackApiFactory>
{
    [Fact]
    public async Task A_monk_sees_the_cost_of_the_technique_and_spends_it()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var monk = await LevelAsync(s, "monk", null, 1, "Monja serena");

        var choice = Assert.Single((await PlanAsync(s.Player, monk.Id)).Choices, c => c.Key == "tecnica-ejemplo");
        var strike = choice.Options.Single(o => o.Index == CalmStrike);
        Assert.Equal(("ki", "Ki", 2, "2 Ki"), (strike.Cost!.Resource, strike.Cost.ResourceName, strike.Cost.Amount, strike.Cost.Label));
        Assert.Equal(("artes-ejemplo-concentracion", "Concentración", 1),
            (choice.Options.Single(o => o.Index == "artes-ejemplo-golpe-centrado").Cost!.Resource,
             choice.Options.Single(o => o.Index == "artes-ejemplo-golpe-centrado").Cost!.ResourceName,
             choice.Options.Single(o => o.Index == "artes-ejemplo-golpe-centrado").Cost!.Amount));
        Assert.Null(choice.Options.Single(o => o.Index == "artes-ejemplo-foco-interior").Cost);

        var after = await ApplyAsync(s.Player, monk.Id, 6,
            new { key = "tecnica-ejemplo", selected = new[] { CalmStrike } },
            new { key = "herramienta-ejemplo", selected = new[] { "thieves-tools" } });
        var cost = Assert.Single(after.OptionCosts);
        Assert.Equal((CalmStrike, "Golpe sereno", "ki", "Ki", 2), (cost.Index, cost.Name, cost.Resource, cost.ResourceName, cost.Amount));
        var spanish = await LocalizedPrerequisiteReasonsTests.GetAsync(s.Player, ItemTestHelpers.CharacterUrl(monk.Id), "es");
        Assert.Equal("Golpe sereno traducido", spanish.GetProperty("optionCosts")[0].GetProperty("name").GetString());
        var ki = Assert.Single(after.Resources, r => r.Key == "ki");
        Assert.Equal(2, ki.Max);
        Assert.Equal([CalmStrike], ki.Options.Select(o => o.Index));
        Assert.Equal([CalmStrike], Assert.Single(after.Combat.Resources, r => r.Key == "ki").Options.Select(o => o.Index));

        var spend = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(monk.Id)}/resources/{ki.Id}/spend", new { amount = cost.Amount });
        Assert.True(spend.IsSuccessStatusCode, await spend.Content.ReadAsStringAsync());
        Assert.Equal(2, (await s.Player.GetCharacterAsync(monk.Id)).Resources.Single(r => r.Key == "ki").Used);

        var again = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(monk.Id)}/resources/{ki.Id}/spend", new { amount = cost.Amount });
        Assert.False(again.IsSuccessStatusCode);
    }

    [Fact]
    public async Task A_cleric_choosing_the_domain_gets_expertise_in_the_skills_it_grants_at_level_1()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var cleric = await LevelAsync(s, "cleric", null, 1, "Clériga sabia");

        var plan = await PlanAsync(s.Player, cleric.Id);
        var keys = plan.Choices.Select(c => c.Key).ToList();
        var subclassKey = plan.Choices.Single(c => c.Kind == "Subclass").Key;
        Assert.True(keys.IndexOf(subclassKey) < keys.IndexOf("pericia-dominio"));
        var expertise = plan.Choices.Single(c => c.Key == "pericia-dominio");
        Assert.Equal(["arcana", "nature"], expertise.Options.Select(o => o.Index).Order());
        Assert.All(expertise.Options, o => Assert.Equal((subclassKey, Domain), (o.Requires!.ChoiceKey, o.Requires.Index)));

        var wrong = await PostLevelUpAsync(s.Player, cleric.Id, 5,
            new { key = subclassKey, selected = new[] { Domain } },
            new { key = "pericia-dominio", selected = new[] { "arcana", "religion" } });
        Assert.Equal(HttpStatusCode.BadRequest, wrong.StatusCode);

        var after = await ApplyAsync(s.Player, cleric.Id, 5,
            new { key = subclassKey, selected = new[] { Domain } },
            new { key = "pericia-dominio", selected = new[] { "arcana", "nature" } });
        Assert.All(new[] { "arcana", "nature" }, skill => Assert.Contains(after.Proficiencies, p => p.Type == "Skill" && SkillKey(p.Key) == skill && p.Expertise));
    }

    [Fact]
    public async Task A_cleric_created_with_the_domain_is_asked_for_the_expertise_at_the_next_level()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var cleric = await LevelAsync(s, "cleric", Domain, 1, "Clérigo erudito");

        var expertise = Assert.Single((await PlanAsync(s.Player, cleric.Id)).Choices, c => c.Key == "pericia-dominio");
        Assert.Equal(["arcana", "nature"], expertise.Options.Select(o => o.Index).Order());
        Assert.All(expertise.Options, o => Assert.Null(o.Requires));

        var after = await ApplyAsync(s.Player, cleric.Id, 5, new { key = "pericia-dominio", selected = new[] { "arcana", "nature" } });
        Assert.All(new[] { "arcana", "nature" }, skill => Assert.Contains(after.Proficiencies, p => p.Type == "Skill" && SkillKey(p.Key) == skill && p.Expertise));
    }

    [Fact]
    public async Task A_skill_picked_at_the_same_level_can_take_the_expertise_and_after_orders_the_choices()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var fighter = await LevelAsync(s, "fighter", null, 2, "Guerrera letrada", languages: ["Common"]);

        var plan = await PlanAsync(s.Player, fighter.Id);
        var keys = plan.Choices.Where(c => c.SubclassIndex == Scholar).Select(c => c.Key).ToList();
        Assert.Equal(["habilidad-erudito", "idioma-erudito", "pericia-erudito"], keys);
        var expertise = plan.Choices.Single(c => c.Key == "pericia-erudito");
        var arcana = expertise.Options.Single(o => o.Index == "arcana");
        Assert.Equal(("habilidad-erudito", "arcana"), (arcana.Requires!.ChoiceKey, arcana.Requires.Index));

        var language = plan.Choices.Single(c => c.Key == "idioma-erudito");
        Assert.False(language.FreeText);
        Assert.Contains(fighter.Proficiencies, p => p.Type == "Language" && p.Key == "Common");
        var common = Assert.Single(language.Options, o => o.Index == "Common");
        Assert.Equal((false, "You already know this language."), (common.Eligible, common.Reason));
        var elvish = Assert.Single(language.Options, o => o.Index == "Elvish");
        Assert.True(elvish.Eligible);
        Assert.Equal("Elvish", elvish.Name);
        Assert.StartsWith("Standard language.", elvish.Description[0], StringComparison.Ordinal);
        Assert.Contains(language.Options, o => o.Index == "Draconic");
        Assert.True(language.Options.Count >= 16);

        var subclassKey = plan.Choices.Single(c => c.Kind == "Subclass").Key;
        var wrong = await PostLevelUpAsync(s.Player, fighter.Id, 7,
            new { key = subclassKey, selected = new[] { Scholar } },
            new { key = "habilidad-erudito", selected = new[] { "arcana" } },
            new { key = "idioma-erudito", selected = new[] { "Elvish" } },
            new { key = "pericia-erudito", selected = new[] { "history" } });
        Assert.Equal(HttpStatusCode.BadRequest, wrong.StatusCode);

        var unknown = await PostLevelUpAsync(s.Player, fighter.Id, 7,
            new { key = subclassKey, selected = new[] { Scholar } },
            new { key = "habilidad-erudito", selected = new[] { "arcana" } },
            new { key = "idioma-erudito", selected = new[] { "Lengua inventada" } },
            new { key = "pericia-erudito", selected = new[] { "arcana" } });
        Assert.Equal(HttpStatusCode.BadRequest, unknown.StatusCode);

        var after = await ApplyAsync(s.Player, fighter.Id, 7,
            new { key = subclassKey, selected = new[] { Scholar } },
            new { key = "habilidad-erudito", selected = new[] { "arcana" } },
            new { key = "idioma-erudito", selected = new[] { "Elvish" } },
            new { key = "pericia-erudito", selected = new[] { "arcana" } });
        Assert.Contains(after.Proficiencies, p => p.Type == "Skill" && SkillKey(p.Key) == "arcana" && p.Expertise);
        Assert.DoesNotContain(after.Proficiencies, p => p.Type == "Skill" && SkillKey(p.Key) == "history");
        Assert.Contains(after.Proficiencies, p => p.Type == "Language" && p.Key == "Elvish");
    }

    [Fact]
    public async Task A_tool_choice_describes_each_tool_with_its_catalog_item()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var monk = await LevelAsync(s, "monk", null, 1, "Monje manitas");

        var choice = Assert.Single((await PlanAsync(s.Player, monk.Id)).Choices, c => c.Key == "herramienta-ejemplo");
        Assert.False(choice.FreeText);
        Assert.Equal(["thieves-tools", "lute"], choice.Options.Select(o => o.Index));
        Assert.Equal("You choose proficiency with one of these tools: you add your proficiency bonus to the checks you make with them. Nota del paquete.", choice.Note);

        var thieves = choice.Options[0];
        Assert.Equal("Thieves' Tools", thieves.Name);
        Assert.Contains("lock picks", Assert.Single(thieves.Description), StringComparison.Ordinal);
        Assert.True(Guid.TryParse(thieves.ItemId, out _), $"itemId: {thieves.ItemId}");

        var lute = choice.Options[1];
        Assert.Equal("Lute", lute.Name);
        Assert.NotNull(lute.ItemId);
        Assert.All(lute.Description, d => Assert.DoesNotContain("bonificador de competencia", d, StringComparison.Ordinal));

        var after = await ApplyAsync(s.Player, monk.Id, 6,
            new { key = "tecnica-ejemplo", selected = new[] { CalmStrike } },
            new { key = "herramienta-ejemplo", selected = new[] { "lute" } });
        Assert.Contains(after.Proficiencies, p => p is { Type: "Tool", Key: "lute" });
    }
}
