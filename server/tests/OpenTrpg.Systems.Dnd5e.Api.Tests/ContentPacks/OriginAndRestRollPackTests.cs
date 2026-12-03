using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class OriginPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class OriginAndRestRollPackTests(OriginPackApiFactory factory) : IClassFixture<OriginPackApiFactory>
{
    [Fact]
    public async Task A_pack_race_asks_for_bonuses_a_skill_and_a_feat_whose_dice_are_rolled_after_long_rests()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync(PacksUrl, new StringContent(JsonSerializer.Serialize(Pack), Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode == HttpStatusCode.Created, await import.Content.ReadAsStringAsync());

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();

        var race = await s.Player.Client.GetFromJsonAsync<RaceDetailDto>("/api/v1/systems/dnd5e/catalog/races/augurios-ejemplo-viajero");
        Assert.Equal((2, 6, 1), (race!.Choices!.AbilityBonuses!.Choose, race.Choices.AbilityBonuses.From.Count, race.Choices.Feats!.Choose));
        Assert.Equal(["cold"], race.Resistances);
        var backgrounds = (await s.Player.Client.GetFromJsonAsync<List<BackgroundDto>>("/api/v1/systems/dnd5e/catalog/backgrounds"))!;
        var lookout = Assert.Single(Assert.Single(backgrounds, b => b.Index == "augurios-ejemplo-vigia").Choices!.Tools);
        Assert.Equal(("base", "Instrumentos de vigía", 1, 0), (lookout.Key, lookout.Label, lookout.Choose, lookout.Fixed.Count));
        var mapper = Assert.Single(backgrounds, b => b.Index == "augurios-ejemplo-cartografo").Choices!;
        Assert.Equal(["navigators-tools", "cartographers-tools"], Assert.Single(mapper.Tools).Fixed.Select(f => f.Index));
        Assert.Equal("survival", Assert.Single(Assert.Single(mapper.Skills).Fixed).Index);

        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Viajera");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            raceIndex = "augurios-ejemplo-viajero",
            backgroundIndex = "augurios-ejemplo-vigia",
            classes = new[] { new { classIndex = "wizard", level = 1 } },
            baseAbilities = new { str = 8, dex = 14, con = 13, @int = 15, wis = 12, cha = 10 },
        });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);

        var plan = await s.Player.Client.GetFromJsonAsync<OriginChoicesDto>(Url(hero.Id));
        Assert.Equal(
            ["background.tools.base", "race.abilityBonuses", "race.feat", "race.skills.libre"],
            plan!.Choices.Where(c => c.Required > 0).Select(c => c.Key).Order());
        Assert.Contains(Assert.Single(plan.Choices, c => c.Key == "race.feat").Options, o => o.Index == "augurios-ejemplo-presagio");
        var fixedSkills = Assert.Single(plan.Choices, c => c.Key == "background.skills.base");
        Assert.Equal((0, 0, "perception"), (fixedSkills.Choose, fixedSkills.Required, Assert.Single(fixedSkills.Fixed).Index));
        var perception = Assert.Single(Assert.Single(plan.Choices, c => c.Key == "race.skills.libre").Options, o => o.Index == "perception");
        Assert.False(perception.Eligible);
        var tools = Assert.Single(plan.Choices, c => c.Key == "background.tools.base");
        Assert.Equal("Instrumentos de vigía", tools.Label);
        Assert.StartsWith("You choose proficiency with one of these tools:", tools.Note, StringComparison.Ordinal);
        var navigators = Assert.Single(tools.Options, o => o.Index == "navigators-tools");
        Assert.Equal("Navigator's Tools", navigators.Name);
        Assert.Contains("navigation", Assert.Single(navigators.Description), StringComparison.OrdinalIgnoreCase);
        Assert.True(Guid.TryParse(navigators.ItemId, out _), $"itemId: {navigators.ItemId}");
        Assert.All(tools.Options, o => Assert.NotNull(o.ItemId));

        var saved = await s.Player.Client.PutAsJsonAsync(Url(hero.Id), new
        {
            choices = new object[]
            {
                new { key = "race.abilityBonuses", selected = new[] { "int", "con" } },
                new { key = "race.skills.libre", selected = new[] { "arcana" } },
                new { key = "race.feat", selected = new { feat = "augurios-ejemplo-presagio" } },
                new { key = "background.tools.base", selected = new[] { "navigators-tools" } },
            },
        });
        Assert.True(saved.StatusCode == HttpStatusCode.OK, await saved.Content.ReadAsStringAsync());
        Assert.True((await saved.Content.ReadFromJsonAsync<OriginChoicesDto>())!.Complete);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);

        var detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Equal(16, detail.Sheet.Abilities["int"].Score);
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Tool", Key: "navigators-tools", Source: "Background" });
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Skill", Key: "perception", Source: "Background" });
        Assert.Contains(detail.Sheet.Resistances, r => r is { DamageType: "cold", Source: "race" });
        var dice = Assert.Single(detail.Resources, r => r.Key == "augurios-ejemplo-dados");
        Assert.Equal((2, "d20", 2, "long", true), (dice.Max, dice.RollOnRest!.Dice, dice.RollOnRest.Count, dice.RollOnRest.Rest, dice.RollsPending));
        Assert.True(detail.RestRollsPending);

        Assert.Equal(HttpStatusCode.BadRequest, (await RollAsync(s.Player, hero.Id, dice.Id, 21, 3)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await RollAsync(s.Player, hero.Id, dice.Id, 14)).StatusCode);
        var rolled = await RollAsync(s.Player, hero.Id, dice.Id, 14, 3);
        Assert.Equal(HttpStatusCode.OK, rolled.StatusCode);
        var afterRoll = (await rolled.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal([14, 3], afterRoll.Resources.Single(r => r.Id == dice.Id).Rolls);
        Assert.False(afterRoll.RestRollsPending);

        var shortRest = await s.Dm.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/rest/short", new { });
        Assert.Equal(HttpStatusCode.OK, shortRest.StatusCode);
        Assert.False((await shortRest.Content.ReadFromJsonAsync<CharacterDetailDto>())!.RestRollsPending);
        var longRest = await s.Dm.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/rest/long", null);
        Assert.Equal(HttpStatusCode.OK, longRest.StatusCode);
        var rested = (await longRest.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.True(rested.RestRollsPending);
        Assert.Empty(rested.Resources.Single(r => r.Id == dice.Id).Rolls);
    }

    [Fact]
    public async Task Invalid_choices_and_roll_on_rest_are_reported_with_their_path()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = new
        {
            formatVersion = 1,
            id = "malos-ejemplo",
            name = "Malos de Ejemplo",
            version = "1.0.0",
            optionSets = new[]
            {
                new
                {
                    setId = "malos-ejemplo-set",
                    name = "Set",
                    options = new[]
                    {
                        new
                        {
                            index = "malos-ejemplo-opcion",
                            name = "Opción",
                            resource = new { key = "malos-ejemplo-dados", name = "Dados", max = 1, recharge = "LongRest", rollOnRest = new { dice = "d7", count = 0, rest = "siesta" } },
                        },
                    },
                },
            },
            races = new[]
            {
                new
                {
                    index = "malos-ejemplo-raza",
                    name = "Raza",
                    speed = 30,
                    size = "Medium",
                    resistances = new[] { "slime" },
                    choices = new { abilityBonuses = new { choose = 2, from = new[] { "luck" } }, skills = new[] { new { key = "malabares", choose = 1, from = new[] { "juggling" } } } },
                },
            },
        };

        var response = await admin.PostAsync(PacksUrl, new StringContent(JsonSerializer.Serialize(pack), Encoding.UTF8, "application/json"));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var body = await response.Content.ReadAsStringAsync();
        foreach (var path in new[] { "rollOnRest.dice", "rollOnRest.count", "rollOnRest.rest", "races[0].resistances[0]", "races[0].choices.abilityBonuses.from[0]", "races[0].choices.skills[0].from[0]" })
        {
            Assert.Contains(path, body);
        }
    }
}
