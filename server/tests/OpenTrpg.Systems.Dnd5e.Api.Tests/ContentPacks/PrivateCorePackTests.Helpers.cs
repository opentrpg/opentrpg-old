using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PrivateCorePackTests
{
    private static async Task<T> GetAsync<T>(HttpClient client, string url)
    {
        var response = await client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, $"{url}: {response.StatusCode}");
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }

    private static async Task<CharacterDetailDto> SheetAsync(CampaignScenario s, string classIndex, string? subclass, int level)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, "Tester");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            classes = new[] { new { classIndex, subclassIndex = subclass, level } },
            baseAbilities = new { str = 15, dex = 15, con = 14, @int = 15, wis = 15, cha = 15 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static async Task<CharacterDetailDto> ActiveAsync(CampaignScenario s, string classIndex, string? subclass, int level)
    {
        var character = await SheetAsync(s, classIndex, subclass, level);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(character.Id)).StatusCode);
        await GrantAsync(s, character.Id);
        return character;
    }

    private static async Task GrantAsync(CampaignScenario s, Guid characterId)
    {
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { characterId } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
    }

    private static async Task<LevelUpPlanDto> PlanAsync(SignedInUser actor, Guid id)
    {
        var response = await actor.Client.GetAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<LevelUpPlanDto>())!;
    }

    private static async Task<CharacterDetailDto> ApplyAsync(SignedInUser actor, Guid id, object body)
    {
        var response = await actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up", body);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static int SubclassLevel(string classIndex) => SrdSubclassLevels[classIndex];

    private static List<object> FirstAnswers(LevelUpPlanDto plan, string? subclass)
    {
        var picked = new Dictionary<string, List<string>>(StringComparer.Ordinal);
        var answers = new List<object>();
        var pending = plan.Choices.Where(c => c.SubclassIndex is null || c.SubclassIndex == subclass).ToList();
        bool Met(OptionRequirementDto? requires) =>
            requires is null || (picked.TryGetValue(requires.ChoiceKey, out var parent) && parent.Contains(requires.Index));

        for (var round = 0; round < 5 && pending.Count > 0; round++)
        {
            foreach (var choice in pending.Where(c => Met(c.Requires)).ToList())
            {
                pending.Remove(choice);
                if (choice.Kind == "AsiOrFeat")
                {
                    answers.Add(new { key = choice.Key, selected = new { asi = new Dictionary<string, int> { ["str"] = 1, ["dex"] = 1 } } });
                    continue;
                }

                List<string> picks = choice.Kind == "Subclass" && subclass is not null ? [subclass]
                    : choice.FreeText ? Enumerable.Range(1, choice.Required).Select(n => $"Free text {n}").ToList()
                    : choice.Options.Where(o => o.Eligible && Met(o.Requires)).Take(choice.Required).Select(o => o.Index).ToList();
                picked[choice.Key] = picks;
                if (choice.Required > 0)
                {
                    answers.Add(new { key = choice.Key, selected = picks });
                }
            }
        }

        return answers;
    }

    private static void AssertPlanShape(LevelUpPlanDto plan, string? subclass)
    {
        var offered = plan.Choices.Where(c => c.Kind == "Subclass").SelectMany(c => c.Options).Select(o => o.Index).ToHashSet(StringComparer.Ordinal);
        Assert.All(plan.Choices.Where(c => c.SubclassIndex is not null), c => Assert.True(
            c.SubclassIndex == subclass || offered.Contains(c.SubclassIndex!),
            $"{c.Key} belongs to a subclass the plan does not offer."));
        Assert.All(plan.Choices.SelectMany(c => c.Options).Where(o => !o.Eligible), o => Assert.False(string.IsNullOrWhiteSpace(o.Reason)));
    }

    private static void AssertResources(CharacterDetailDto sheet, JsonObject subclass, int level)
    {
        foreach (var (_, feature) in Features(subclass).Where(f => f.Level <= level && f.Feature["resource"] is not null))
        {
            var resource = feature["resource"]!;
            var (present, max) = ResourceAt(resource["max"], level);
            if (!present)
            {
                continue;
            }

            var found = Assert.Single(sheet.Resources, r => r.Key == Str(resource, "key"));
            Assert.True(found.IsAuto);
            Assert.Equal(Str(resource, "recharge") ?? "LongRest", found.Recharge);
            Assert.Contains(Str(feature, "name") ?? string.Empty, found.Source);
            if (max is { } expected)
            {
                Assert.Equal(expected, found.Max);
            }
        }
    }

    private static string? FindPack()
    {
        for (var directory = new DirectoryInfo(AppContext.BaseDirectory); directory is not null; directory = directory.Parent)
        {
            var candidate = Path.Combine(directory.FullName, "content-packs", PackFileName);
            if (File.Exists(candidate))
            {
                return candidate;
            }
        }

        return null;
    }
}
