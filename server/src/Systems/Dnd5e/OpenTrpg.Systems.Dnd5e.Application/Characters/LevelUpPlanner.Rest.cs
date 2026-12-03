using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class LevelUpPlanner
{
    public async Task<IReadOnlyList<PlannedChoice>> BuildRestReplacementsAsync(Dnd5eCharacter character, RestKind kind, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(character);
        var rest = ChoiceReplace.RestOf(kind);
        var allClasses = await catalog.ListClassesAsync(cancellationToken);
        var picks = character.ActivePicks();
        var keys = new HashSet<string>(StringComparer.Ordinal);
        var result = new List<PlannedChoice>();
        CharacterSheet? sheet = null;
        foreach (var entry in character.OrderedClasses)
        {
            var definition = allClasses.FirstOrDefault(c => c.Index == entry.ClassIndex) ?? await catalog.GetClassAsync(entry.ClassIndex, cancellationToken);
            if (definition is null)
            {
                continue;
            }

            var candidates = (await catalog.ListLevelChoiceRulesAsync(definition.Index, cancellationToken))
                .Where(r => r.Level <= entry.Level && (r.SubclassIndex is null || r.SubclassIndex == entry.SubclassIndex))
                .ToList();
            var classPicks = picks.Where(p => p.ClassIndex == definition.Index && p.SetId is not null).ToList();
            if (classPicks.Count > 0)
            {
                foreach (var option in await catalog.ListOptionsByIndexAsync(classPicks.Select(p => p.Item.Index).Distinct(StringComparer.Ordinal).ToList(), cancellationToken))
                {
                    var taken = classPicks.Where(p => p.Item.Index == option.Index).Min(p => p.Level);
                    candidates.AddRange(option.Choices.Select(r => r.ToRule(option.Index, definition.Index, null, taken)));
                    candidates.AddRange(option.LevelChoices
                        .Where(r => r.Level is { } level && level <= entry.Level)
                        .Select(r => r.ToRule(option.Index, definition.Index, null, r.Level!.Value)));
                }
            }

            var rules = candidates
                .Where(r => r.Replace?.AllowsOnRest(rest) == true)
                .GroupBy(r => r.Key, StringComparer.Ordinal)
                .Select(g => g.MaxBy(r => r.Level)!)
                .Where(r => keys.Add(r.Key))
                .Select(r => AtLevel(r, entry.Level, 0))
                .ToList();
            if (rules.Count == 0)
            {
                continue;
            }

            sheet ??= await sheets.CalculateAsync(character, cancellationToken);
            var subclasses = await catalog.ListSubclassesAsync(definition.Index, cancellationToken);
            var classLevel = (await catalog.ListClassLevelsAsync(definition.Index, cancellationToken)).FirstOrDefault(l => l.Level == entry.Level);
            var (choices, _) = await PlanChoicesAsync(
                new ChoicesInput(character, sheet, definition, entry.SubclassIndex, entry.Level, character.TotalLevel, LevelChoiceOrder.Sort(rules), classLevel, subclasses, allClasses,
                    new HashSet<string>(StringComparer.Ordinal), null, null, rest),
                cancellationToken);
            result.AddRange(choices.Where(c => c.Requires is null && c.Replace is not null && rules.Any(r => r.Key == c.Rule.Key)));
        }

        return result;
    }
}
