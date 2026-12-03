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
    private static List<object> Answers(LevelUpPlanDto plan, CharacterDetailDto hero, List<string> problems, List<string> notes, string where)
    {
        var scores = hero.System().Sheet.Abilities.ToDictionary(a => a.Key, a => a.Value.Score);
        var chosenSubclass = plan.Choices.FirstOrDefault(c => c.Kind == "Subclass")?.Options.FirstOrDefault(o => o.Eligible)?.Index
            ?? hero.System().Classes.FirstOrDefault(c => c.ClassIndex == plan.ClassIndex)?.SubclassIndex;
        var picked = new Dictionary<string, List<string>>(StringComparer.Ordinal);
        var taken = new HashSet<string>(StringComparer.Ordinal);
        var answers = new List<object>();
        var pending = plan.Choices.Where(c => c.SubclassIndex is null || c.SubclassIndex == chosenSubclass).ToList();

        bool progress;
        do
        {
            progress = false;
            foreach (var choice in pending.ToList())
            {
                if (choice.Requires is { } requires && !(picked.TryGetValue(requires.ChoiceKey, out var parent) && parent.Contains(requires.Index)))
                {
                    continue;
                }

                pending.Remove(choice);
                progress = true;
                if (choice.Required <= 0 && choice.Choose <= 0)
                {
                    continue;
                }

                if (choice.Warning is not null || choice.Required < choice.Choose && choice.Replace is null)
                {
                    (choice.Kind is "Skill" or "Expertise" ? notes : problems).Add($"{where}: {choice.Key} ({choice.Kind}) asks for {choice.Choose} but only allows {choice.Required}: {choice.Warning}");
                }

                if (choice.Required <= 0)
                {
                    continue;
                }

                if (choice.Kind == "AsiOrFeat")
                {
                    var feat = choice.Options.FirstOrDefault(o => o.Eligible && o.Requires is null && !taken.Contains(o.Index));
                    if (feat is null)
                    {
                        var lowest = scores.Where(a => a.Value < 20).OrderBy(a => a.Value).ThenBy(a => a.Key).Take(2).Select(a => a.Key).ToList();
                        answers.Add(new { key = choice.Key, selected = new { asi = lowest.ToDictionary(a => a, _ => 1) } });
                        picked[choice.Key] = [];
                        continue;
                    }

                    var ability = feat.AbilityIncrease is { } increase
                        ? (increase.From.Count > 0 ? increase.From : Abilities).Select(a => a.ToLowerInvariant()).FirstOrDefault(a => scores.GetValueOrDefault(a) < 20)
                            ?? (increase.From.Count > 0 ? increase.From[0] : "str")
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
                    var texts = Enumerable.Range(1, choice.Required).Select(n => $"Free text {n}").ToArray();
                    answers.Add(new { key = choice.Key, selected = texts });
                    picked[choice.Key] = [.. texts];
                    continue;
                }

                var picks = new List<string>();
                foreach (var option in choice.Options.Where(o => o.Eligible && (choice.SetId is null || !taken.Contains(o.Index))))
                {
                    if (picks.Count == choice.Required)
                    {
                        break;
                    }

                    if (option.Requires is { } needs && !(picked.TryGetValue(needs.ChoiceKey, out var others) && others.Contains(needs.Index)))
                    {
                        continue;
                    }

                    picks.Add(option.Index);
                }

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
}
