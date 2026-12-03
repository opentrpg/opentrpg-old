using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.OriginChoices;

[Collection(CatalogCollection.Name)]
public partial class OriginChoicesEndpointsTests(CatalogApiFactory factory)
{
    private static readonly object Scores = new { str = 10, dex = 14, con = 14, @int = 12, wis = 10, cha = 15 };

    [Fact]
    public async Task The_catalog_exposes_the_normalized_choices_of_races_subraces_and_backgrounds()
    {
        var s = await factory.CreateCampaignScenarioAsync();

        var halfElf = await GetAsync<RaceDetailDto>(s.Player, "/api/v1/systems/dnd5e/catalog/races/half-elf");
        Assert.Equal((2, 1), (halfElf.Choices!.AbilityBonuses!.Choose, halfElf.Choices.AbilityBonuses.Amount));
        Assert.DoesNotContain(halfElf.Choices.AbilityBonuses.From, o => o.Index == "cha");
        var versatility = Assert.Single(halfElf.Choices.Skills);
        Assert.Equal(("skill-versatility", 2), (versatility.Key, versatility.Choose));
        Assert.Contains(versatility.From, o => o is { Index: "stealth", Name: "Stealth" });
        Assert.Equal(("base", 1), (Assert.Single(halfElf.Choices.Languages).Key, halfElf.Choices.Languages[0].Choose));

        var dragonborn = await GetAsync<RaceDetailDto>(s.Player, "/api/v1/systems/dnd5e/catalog/races/dragonborn");
        var ancestry = Assert.Single(dragonborn.Choices!.TraitOptions);
        Assert.Equal(("draconic-ancestry", 1, 10), (ancestry.Key, ancestry.Choose, ancestry.Options.Count));
        var red = Assert.Single(ancestry.Options, o => o.Index == "draconic-ancestry-red");
        Assert.Equal(("fire", "15 ft. cone", "dex"), (red.DamageType, red.BreathWeapon!.Area, red.BreathWeapon.SaveAbility));

        var elf = await GetAsync<RaceDetailDto>(s.Player, "/api/v1/systems/dnd5e/catalog/races/elf");
        var highElf = Assert.Single(elf.Subraces, r => r.Index == "high-elf");
        Assert.Equal(("wizard", 1), (highElf.Choices!.Cantrip!.SpellList, highElf.Choices.Cantrip.Choose));
        Assert.Contains(highElf.Choices.Cantrip.From, o => o.Index == "mage-hand");

        var dwarf = await GetAsync<RaceDetailDto>(s.Player, "/api/v1/systems/dnd5e/catalog/races/dwarf");
        Assert.Equal(["poison"], dwarf.Resistances);
        Assert.Contains(Assert.Single(dwarf.Choices!.Tools).From, o => o is { Index: "smiths-tools", Name: "Smith's Tools" });

        var human = await GetAsync<RaceDetailDto>(s.Player, "/api/v1/systems/dnd5e/catalog/races/human");
        Assert.Null(human.Choices!.AbilityBonuses);
        Assert.Equal(1, Assert.Single(human.Choices.Languages).Choose);

        var acolyte = Assert.Single(await GetAsync<List<BackgroundDto>>(s.Player, "/api/v1/systems/dnd5e/catalog/backgrounds"), b => b.Index == "acolyte");
        Assert.Equal((2, 0), (Assert.Single(acolyte.Choices!.Languages).Choose, acolyte.Choices.Languages[0].From.Count));
        Assert.Equal(["insight", "religion"], Assert.Single(acolyte.Choices.Skills).Fixed.Select(f => f.Index));
    }

    [Fact]
    public async Task A_half_elf_asks_for_two_ability_bonuses_and_two_skills_before_activation()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await DraftAsync(s, "half-elf", null, "barbarian");

        var plan = await OriginAsync(s.Player, hero.Id);
        Assert.False(plan.Complete);
        var abilities = Assert.Single(plan.Choices, c => c.Key == "race.abilityBonuses");
        Assert.Equal(("AbilityBonus", "race", 2, 2, 1), (abilities.Kind, abilities.Source, abilities.Choose, abilities.Required, abilities.Amount));
        var skills = Assert.Single(plan.Choices, c => c.Key == "race.skills.skill-versatility");
        Assert.Equal(("Skill", 2, 2), (skills.Kind, skills.Choose, skills.Required));
        var languages = Assert.Single(plan.Choices, c => c.Key == "race.languages.base");
        Assert.Equal(0, languages.Required);

        var activate = await s.Dm.Client.PostAsync($"{ItemTestHelpers.CharacterUrl(hero.Id)}/activate", null);
        Assert.Equal(HttpStatusCode.BadRequest, activate.StatusCode);
        Assert.Equal("origin-choices-incomplete", (await activate.ReadProblemAsync()).GetProperty("code").GetString());
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Player.Client.PostAsync($"{ItemTestHelpers.CharacterUrl(hero.Id)}/submit", null)).StatusCode);

        var wrong = await SaveAsync(s.Player, hero.Id, new { key = "race.abilityBonuses", selected = new[] { "dex" } });
        Assert.Equal(HttpStatusCode.BadRequest, wrong.StatusCode);
        var charisma = await SaveAsync(s.Player, hero.Id, new { key = "race.abilityBonuses", selected = new[] { "cha", "dex" } });
        Assert.Equal(HttpStatusCode.BadRequest, charisma.StatusCode);

        var saved = await SaveOkAsync(s.Player, hero.Id,
            new { key = "race.abilityBonuses", selected = new[] { "dex", "con" } },
            new { key = "race.skills.skill-versatility", selected = new[] { "stealth", "insight" } },
            new { key = "race.languages.base", selected = new[] { "Dwarvish" } });
        Assert.True(saved.Complete);

        var detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Equal(14 + 1, detail.Sheet.Abilities["dex"].Score);
        Assert.Equal(15 + 2, detail.Sheet.Abilities["cha"].Score);
        Assert.Contains(detail.Sheet.Breakdowns["ability.dex"].Parts, p => p is { Source: "race", Label: "Race (choice)", Value: 1 });
        Assert.Contains(detail.Sheet.Breakdowns["ability.con"].Parts, p => p is { Source: "race", Value: 1 });
        Assert.True(detail.Sheet.Skills.Single(k => k.Index == "stealth").Proficient);
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Skill", Key: "insight", Source: "Race" });
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Language", Key: "Dwarvish", Source: "Race" });
        var choice = Assert.Single(detail.Choices, c => c.Key == "race.abilityBonuses");
        Assert.Equal((0, (string?)null), (choice.Level, choice.ClassIndex));

        await PatchSheetAsync(s.Player, hero.Id, new { proficiencies = new[] { new { type = "Skill", key = "acrobatics", expertise = false } } });
        Assert.True((await s.Player.GetCharacterAsync(hero.Id)).Sheet.Skills.Single(k => k.Index == "insight").Proficient);

        var activated = await s.Dm.Client.PostAsync($"{ItemTestHelpers.CharacterUrl(hero.Id)}/activate", null);
        Assert.Equal(HttpStatusCode.OK, activated.StatusCode);
    }

    [Fact]
    public async Task Only_the_owner_of_a_draft_or_a_dm_change_the_choices()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await DraftAsync(s, "dwarf", "hill-dwarf", "barbarian");
        var tools = Assert.Single((await OriginAsync(s.Player, hero.Id)).Choices, c => c.Key == "race.tools.tool-proficiency");
        Assert.Equal(1, tools.Required);

        Assert.Equal(HttpStatusCode.NotFound, (await SaveAsync(s.Outsider, hero.Id, new { key = "race.tools.tool-proficiency", selected = new[] { "smiths-tools" } })).StatusCode);
        await SaveOkAsync(s.Player, hero.Id, new { key = "race.tools.tool-proficiency", selected = new[] { "smiths-tools" } });
        var detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Contains(detail.Proficiencies, p => p is { Type: "Tool", Key: "smiths-tools", Source: "Race" });
        Assert.Equal(["poison"], detail.Sheet.Resistances.Select(r => r.DamageType));

        Assert.Equal(HttpStatusCode.OK, (await s.Dm.Client.PostAsync($"{ItemTestHelpers.CharacterUrl(hero.Id)}/activate", null)).StatusCode);
        Assert.Equal(HttpStatusCode.Conflict, (await SaveAsync(s.Player, hero.Id, new { key = "race.tools.tool-proficiency", selected = new[] { "masons-tools" } })).StatusCode);
        await SaveOkAsync(s.Dm, hero.Id, new { key = "race.tools.tool-proficiency", selected = new[] { "masons-tools" } });

        var after = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Contains(after.Proficiencies, p => p is { Type: "Tool", Key: "masons-tools" });
        Assert.DoesNotContain(after.Proficiencies, p => p is { Type: "Tool", Key: "smiths-tools" });
    }

    private static string Url(Guid id) => $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/origin-choices";

    private static async Task<CharacterDetailDto> DraftAsync(CampaignScenario s, string race, string? subrace, string classIndex)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId);
        await PatchSheetAsync(s.Player, character.Id, new
        {
            raceIndex = race,
            subraceIndex = subrace,
            classes = new[] { new { classIndex, level = 1 } },
            baseAbilities = Scores,
        });
        return await s.Player.GetCharacterAsync(character.Id);
    }

    private static async Task PatchSheetAsync(SignedInUser actor, Guid id, object patch)
    {
        var response = await actor.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", patch);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
    }

    private static async Task<OriginChoicesDto> OriginAsync(SignedInUser actor, Guid id) => await GetAsync<OriginChoicesDto>(actor, Url(id));

    private static Task<HttpResponseMessage> SaveAsync(SignedInUser actor, Guid id, params object[] choices) =>
        actor.Client.PutAsJsonAsync(Url(id), new { choices });

    private static async Task<OriginChoicesDto> SaveOkAsync(SignedInUser actor, Guid id, params object[] choices)
    {
        var response = await SaveAsync(actor, id, choices);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<OriginChoicesDto>())!;
    }

    private static async Task<T> GetAsync<T>(SignedInUser actor, string url)
    {
        var response = await actor.Client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }
}
