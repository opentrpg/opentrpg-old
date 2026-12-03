using System.Diagnostics;
using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using Xunit.Abstractions;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PrivateThirdPartyPackTests
{
    private static List<object> OriginAnswers(OriginChoicesDto plan, CharacterDetailDto hero, List<string> problems, List<string> notes, string where)
    {
        var scores = hero.System().Sheet.Abilities.ToDictionary(a => a.Key, a => a.Value.Score);
        var answers = new List<object>();
        var picked = new Dictionary<string, List<string>>(StringComparer.Ordinal);
        var taken = new HashSet<string>(StringComparer.Ordinal);
        bool Met(OptionRequirementDto? requires) => requires is null || (picked.TryGetValue(requires.ChoiceKey, out var parent) && parent.Contains(requires.Index));
        var pending = plan.Choices.Where(c => c.Choose > 0).ToList();
        bool progress;
        do
        {
            progress = false;
            foreach (var choice in pending.ToList())
            {
                if (!Met(choice.Requires))
                {
                    continue;
                }

                pending.Remove(choice);
                progress = true;
                if (choice.Source == OriginChoicesPlanner.ClassSource && choice.Required < choice.Choose)
                {
                    (choice.Kind is "Skill" or "Expertise" ? notes : problems).Add($"{where}: {choice.Key} ({choice.Kind}) asks for {choice.Choose} but only allows {choice.Required}: {choice.Warning}");
                }

                if (choice.Kind is "Feat" or "AsiOrFeat")
                {
                    var feat = choice.Options.FirstOrDefault(o => o.Eligible && Met(o.Requires) && !taken.Contains(o.Index));
                    if (feat is null)
                    {
                        if (choice.Kind == "AsiOrFeat" && choice.Required > 0)
                        {
                            var lowest = scores.Where(a => a.Value < 20).OrderBy(a => a.Value).ThenBy(a => a.Key).Take(2).Select(a => a.Key).ToList();
                            answers.Add(new { key = choice.Key, selected = new { asi = lowest.ToDictionary(a => a, _ => 1) } });
                        }
                        else if (choice.Required > 0)
                        {
                            problems.Add($"{where}: {choice.Key} has no eligible feat.");
                        }

                        picked[choice.Key] = [];
                        continue;
                    }

                    var ability = feat.AbilityIncrease is { } increase
                        ? (increase.From.Count > 0 ? increase.From : Abilities).Select(a => a.ToLowerInvariant()).FirstOrDefault(a => scores.GetValueOrDefault(a) < 20)
                        : null;
                    var removed = feat.RemoveSavingThrows is { } remove && remove.From.Count != remove.Choose
                        ? (remove.From.Count > 0 ? remove.From : hero.System().Proficiencies.Where(p => p.Type == "SavingThrow").Select(p => p.Key)).Take(remove.Choose).ToArray()
                        : null;
                    answers.Add(new { key = choice.Key, selected = FeatAnswer(feat.Index, ability, removed) });
                    picked[choice.Key] = [feat.Index];
                    taken.Add(feat.Index);
                    continue;
                }

                if (choice.FreeText)
                {
                    var texts = Enumerable.Range(1, choice.Choose).Select(n => $"Free text {n}").ToArray();
                    answers.Add(new { key = choice.Key, selected = texts });
                    picked[choice.Key] = [.. texts];
                    continue;
                }

                var count = choice.Source == OriginChoicesPlanner.ClassSource ? choice.Required : choice.Choose;
                var picks = choice.Options
                    .Where(o => o.Eligible && Met(o.Requires) && (choice.SetId is null || !taken.Contains(o.Index)))
                    .Take(count)
                    .Select(o => o.Index)
                    .ToList();
                if (picks.Count < choice.Required)
                {
                    problems.Add($"{where}: {choice.Key} ({choice.Kind}) requires {choice.Required} but only {picks.Count} options are eligible.");
                }

                answers.Add(new { key = choice.Key, selected = picks.ToArray() });
                picked[choice.Key] = picks;
                if (choice.SetId is not null)
                {
                    taken.UnionWith(picks);
                }
            }
        }
        while (progress && pending.Count > 0);

        return answers;
    }

    private static Dictionary<string, object> FeatAnswer(string feat, string? ability, string[]? removed)
    {
        var answer = new Dictionary<string, object> { ["feat"] = feat };
        if (ability is not null)
        {
            answer["ability"] = ability;
        }

        if (removed is not null)
        {
            answer["removedSavingThrows"] = removed;
        }

        return answer;
    }

    private static async Task<Guid> SrdFighterAsync(CampaignScenario s)
    {
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, "Fighter");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            raceIndex = "human",
            backgroundIndex = "acolyte",
            applyRacialBonuses = true,
            baseAbilities = new { str = 15, dex = 14, con = 13, @int = 12, wis = 10, cha = 8 },
            classes = new[] { new { classIndex = "fighter", subclassIndex = "champion", level = 5 } },
            proficiencies = new[]
            {
                new { type = "SavingThrow", key = "str", expertise = false, source = "Class" },
                new { type = "SavingThrow", key = "con", expertise = false, source = "Class" },
                new { type = "Skill", key = "athletics", expertise = false, source = "Class" },
                new { type = "Skill", key = "perception", expertise = false, source = "Class" },
            },
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(character.Id)).StatusCode);
        return character.Id;
    }

    private static async Task<JsonObject> RawDetailAsync(SignedInUser actor, Guid id)
    {
        var response = await actor.Client.GetAsync(ItemTestHelpers.CharacterUrl(id));
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return JsonNode.Parse(await response.Content.ReadAsStringAsync())!.AsObject();
    }

    private static string Normalized(JsonObject detail)
    {
        var copy = detail.DeepClone();
        Strip(copy);
        return copy.ToJsonString();
    }

    private static void Strip(JsonNode? node)
    {
        switch (node)
        {
            case JsonObject obj:
                foreach (var key in obj.Select(p => p.Key).ToList())
                {
                    if (Volatile.Contains(key))
                    {
                        obj.Remove(key);
                    }
                    else
                    {
                        Strip(obj[key]);
                    }
                }

                break;
            case JsonArray array:
                foreach (var item in array)
                {
                    Strip(item);
                }

                break;
        }
    }
}
