using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.LevelUp;

[Collection(CatalogCollection.Name)]
public partial class LevelUpWalkthroughTests(CatalogApiFactory factory)
{
    private static readonly string[] Skills = ["athletics", "perception", "stealth", "arcana"];

    [Theory]
    [InlineData("barbarian")]
    [InlineData("bard")]
    [InlineData("cleric")]
    [InlineData("druid")]
    [InlineData("fighter")]
    [InlineData("monk")]
    [InlineData("paladin")]
    [InlineData("ranger")]
    [InlineData("rogue")]
    [InlineData("sorcerer")]
    [InlineData("warlock")]
    [InlineData("wizard")]
    public async Task Every_level_asks_for_what_the_srd_grants(string classIndex)
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var levels = (await s.Player.Client.GetFromJsonAsync<ClassDetailDto>($"/api/v1/systems/dnd5e/catalog/classes/{classIndex}"))!.Levels
            .ToDictionary(l => l.Level);
        var hero = await CreateAsync(s, classIndex);
        var problems = new List<string>();
        var subclassAsked = false;
        string? subclass = null;

        for (var level = 2; level <= 20; level++)
        {
            await GrantAsync(s, hero.Id);
            var plan = await PlanAsync(s.Player, hero.Id);
            Assert.Equal((classIndex, level), (plan.ClassIndex, plan.ClassLevel));

            void Check(string key, string kind, int choose, string? subclassIndex = null)
            {
                var choice = plan.Choices.FirstOrDefault(c => c.Key == key && c.Kind == kind && c.SubclassIndex == subclassIndex);
                if (choice is null)
                {
                    problems.Add($"{classIndex} {level}: missing choice {key} ({kind}, {choose}).");
                }
                else if (choice.Choose != choose || choice.Required != choose)
                {
                    problems.Add($"{classIndex} {level}: {key} ofrece {choice.Choose} y exige {choice.Required}; el SRD da {choose}. {choice.Warning}");
                }
            }

            if (AsiLevels(classIndex).Contains(level))
            {
                Check("asi", "AsiOrFeat", 1);
            }

            if (level >= SubclassLevel(classIndex) && !subclassAsked)
            {
                Check("subclass", "Subclass", 1);
                subclassAsked = true;
                subclass = plan.Choices.FirstOrDefault(c => c.Kind == "Subclass")?.Options.FirstOrDefault()?.Index;
            }

            var cantrips = (levels[level].CantripsKnown ?? 0) - (levels[level - 1].CantripsKnown ?? 0);
            if (cantrips > 0)
            {
                Check("cantrips", "CantripsKnown", cantrips);
            }

            var spells = (levels[level].SpellsKnown ?? 0) - (levels[level - 1].SpellsKnown ?? 0);
            if (spells > 0)
            {
                var asked = plan.Choices.Where(c => c.SubclassIndex is null && c.Kind == "SpellsKnown" && c.Key is "spells-known" or "magical-secrets").ToList();
                if (asked.Sum(c => c.Required) != spells || asked.Any(c => c.Required != c.Choose))
                {
                    problems.Add($"{classIndex} {level}: conjuros conocidos pedidos {asked.Sum(c => c.Required)} (SRD +{spells}).");
                }
            }

            if (classIndex == "wizard")
            {
                Check("spellbook", "SpellbookSpells", 2);
            }

            if (MysticArcanumLevel(classIndex, level) is { } arcanum)
            {
                Check("mystic-arcanum", "SpellsKnown", 1);
                var options = plan.Choices.First(c => c.Key == "mystic-arcanum").Options;
                Assert.All(options, o => Assert.Equal(arcanum, o.SpellLevel));
            }

            foreach (var (key, kind, choose) in Expected(classIndex, level))
            {
                Check(key, kind, choose);
            }

            foreach (var choice in plan.Choices.Where(c => c.Choose > 0 && (c.SubclassIndex is null || c.SubclassIndex == subclass)))
            {
                if (choice.Required < choice.Choose)
                {
                    problems.Add($"{classIndex} {level}: {choice.Key} exige {choice.Required} de {choice.Choose}: {choice.Warning}");
                }
            }

            hero = await ApplyAsync(s.Player, hero.Id, new
            {
                classIndex,
                hitPointsRolled = 1,
                choices = Answers(plan, hero, subclass),
            });
            Assert.Equal(level, hero.Classes.Single().Level);
            subclass = hero.Classes.Single().SubclassIndex;
        }

        Assert.True(problems.Count == 0, string.Join("\n", problems));
        Assert.Equal(20, hero.Classes.Sum(c => c.Level));
    }

    private static object[] Answers(LevelUpPlanDto plan, CharacterDetailDto hero, string? subclass)
    {
        var chosenSubclass = plan.Choices.FirstOrDefault(c => c.Kind == "Subclass")?.Options.FirstOrDefault()?.Index ?? subclass;
        var answers = new List<object>();
        foreach (var choice in plan.Choices.Where(c => c.Required > 0 && (c.SubclassIndex is null || c.SubclassIndex == chosenSubclass)))
        {
            if (choice.Kind == "AsiOrFeat")
            {
                var lowest = hero.Sheet.Abilities.Where(a => a.Value.Score < 20).OrderBy(a => a.Value.Score).ThenBy(a => a.Key).Take(2).Select(a => a.Key).ToList();
                answers.Add(new { key = choice.Key, selected = new { asi = lowest.ToDictionary(a => a, _ => 1) } });
            }
            else if (choice.FreeText)
            {
                answers.Add(new { key = choice.Key, selected = Enumerable.Range(1, choice.Required).Select(i => $"Texto {i}").ToArray() });
            }
            else
            {
                var picks = choice.Options.Where(o => o.Eligible).OrderByDescending(o => o.SpellLevel ?? 0).Take(choice.Required).Select(o => o.Index).ToArray();
                answers.Add(new { key = choice.Key, selected = picks });
            }
        }

        return answers.ToArray();
    }

    private static async Task<CharacterDetailDto> CreateAsync(CampaignScenario s, string classIndex, int level = 1, object? scores = null, string[]? skills = null)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, classIndex);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex, level } },
            baseAbilities = scores ?? new { str = 10, dex = 10, con = 10, @int = 10, wis = 10, cha = 10 },
            applyRacialBonuses = false,
            proficiencies = (skills ?? Skills).Select(key => new { type = "Skill", key, expertise = false }).ToArray(),
        });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(character.Id)).StatusCode);
        return await s.Player.GetCharacterAsync(character.Id);
    }

    private static async Task GrantAsync(CampaignScenario s, Guid characterId)
    {
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { characterId } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
    }

    private static async Task<LevelUpPlanDto> PlanAsync(SignedInUser actor, Guid id, string? classIndex = null)
    {
        var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up";
        var response = await actor.Client.GetAsync(classIndex is null ? url : $"{url}?classIndex={classIndex}");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<LevelUpPlanDto>())!;
    }

    private static async Task<CharacterDetailDto> ApplyAsync(SignedInUser actor, Guid id, object body)
    {
        var response = await actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up", body);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
