using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class LevelChoiceOrder
{
    public static bool GivesSkills(LevelChoiceKind kind) =>
        kind is LevelChoiceKind.Skill or LevelChoiceKind.Subclass or LevelChoiceKind.OptionSet or LevelChoiceKind.Custom or LevelChoiceKind.AsiOrFeat;

    public static List<LevelChoiceRule> Sort(IReadOnlyList<LevelChoiceRule> rules)
    {
        ArgumentNullException.ThrowIfNull(rules);
        var count = rules.Count;
        var explicitBefore = new List<int>[count];
        for (var i = 0; i < count; i++)
        {
            explicitBefore[i] = [];
            if (rules[i].After is { Length: > 0 } after && Find(rules, after, rules[i].SubclassIndex, i) is { } j)
            {
                explicitBefore[i].Add(j);
            }
        }

        bool ExplicitlyAfter(int a, int b)
        {
            var seen = new HashSet<int>();
            var pending = new Stack<int>(explicitBefore[a]);
            while (pending.Count > 0)
            {
                var current = pending.Pop();
                if (current == b)
                {
                    return true;
                }

                if (seen.Add(current))
                {
                    foreach (var next in explicitBefore[current])
                    {
                        pending.Push(next);
                    }
                }
            }

            return false;
        }

        var before = new HashSet<int>[count];
        for (var i = 0; i < count; i++)
        {
            before[i] = [.. explicitBefore[i]];
            if (rules[i].Kind != LevelChoiceKind.Expertise)
            {
                continue;
            }

            for (var j = 0; j < count; j++)
            {
                if (j != i && GivesSkills(rules[j].Kind) && !ExplicitlyAfter(j, i))
                {
                    before[i].Add(j);
                }
            }
        }

        var placed = new bool[count];
        var result = new List<LevelChoiceRule>(count);
        while (result.Count < count)
        {
            var next = -1;
            for (var i = 0; i < count && next < 0; i++)
            {
                if (!placed[i] && before[i].All(j => placed[j]))
                {
                    next = i;
                }
            }

            if (next < 0)
            {
                next = Array.IndexOf(placed, false);
            }

            placed[next] = true;
            result.Add(rules[next]);
        }

        return result;
    }

    private static int? Find(IReadOnlyList<LevelChoiceRule> rules, string key, string? subclassIndex, int self)
    {
        int? any = null;
        for (var j = 0; j < rules.Count; j++)
        {
            if (j == self || rules[j].Key != key)
            {
                continue;
            }

            if (rules[j].SubclassIndex == subclassIndex)
            {
                return j;
            }

            any ??= j;
        }

        return any;
    }
}
