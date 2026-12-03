using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static class LinkedChoices
{
    private const int Rounds = 3;

    public static void EnsureNotAnswered(PlannedChoice choice, bool answered)
    {
        ArgumentNullException.ThrowIfNull(choice);
        if (choice.IsSame && answered)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharChoiceLinkedNotAnswered, choice.ShownName));
        }
    }

    public static void Check(PlannedChoice choice, ChoiceSelection? selection, Func<string, string?> linkedAnswer)
    {
        ArgumentNullException.ThrowIfNull(choice);
        ArgumentNullException.ThrowIfNull(linkedAnswer);
        if (choice.LinkedTo is not { Rule: ChoiceLink.Within } link || selection is null)
        {
            return;
        }

        var parent = linkedAnswer(link.ChoiceKey);
        foreach (var item in selection.Selected)
        {
            if (choice.Option(item.Index)?.Definition?.Parent is not { } own || own != parent)
            {
                throw AppException.Validation("choices", string.Format(Strings.CharChoiceOutsideLinked, (choice.Option(item.Index) is { } shown ? choice.Shown(shown) : item.Name), choice.ShownName));
            }
        }
    }

    public static Func<string, string?> Answers(IReadOnlyDictionary<string, LevelChoiceAnswers.Answer> answers, Func<string, string?> stored) =>
        key => answers.TryGetValue(key, out var answer) ? answer.Selected.FirstOrDefault() : stored(key);

    public static Func<string, string?> Stored(Dnd5eCharacter character, string? classIndex) =>
        key => character.ActivePicks().FirstOrDefault(p => p.ClassIndex == classIndex && p.Key == key)?.Item.Index;

    public static async Task SyncAsync(ICatalogRepository catalog, Dnd5eCharacter character, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var owners = character.ActivePicks().Where(p => p.ClassIndex is not null && p.SetId is not null).Select(p => p.Item.Index)
            .Concat(character.Choices.Where(c => c.ClassIndex is not null && c.Key.Contains('/', StringComparison.Ordinal)).Select(c => c.Key[..c.Key.IndexOf('/', StringComparison.Ordinal)]))
            .Distinct(StringComparer.Ordinal)
            .ToList();
        if (owners.Count == 0)
        {
            return;
        }

        var definitions = (await catalog.ListOptionsByIndexAsync(owners, cancellationToken)).Where(d => SameRules(d).Any()).ToDictionary(d => d.Index, StringComparer.Ordinal);
        for (var round = 0; round < Rounds && definitions.Count > 0; round++)
        {
            if (!SyncRound(character, definitions, now))
            {
                return;
            }
        }
    }

    private static IEnumerable<OptionChoiceRule> SameRules(OptionDefinition definition) =>
        definition.Choices.Concat(definition.LevelChoices).Where(r => r.LinkedTo is { IsSame: true });

    private static bool SyncRound(Dnd5eCharacter character, Dictionary<string, OptionDefinition> definitions, DateTimeOffset now)
    {
        var picks = character.ActivePicks();
        var owners = picks.Where(p => p.ClassIndex is not null && p.SetId is not null && definitions.ContainsKey(p.Item.Index))
            .GroupBy(p => (p.ClassIndex, p.Item.Index))
            .Select(g => g.MinBy(p => p.Level)!)
            .ToList();
        var changed = false;
        foreach (var stored in character.Choices.Where(c => c.ClassIndex is not null).ToList())
        {
            var slash = stored.Key.IndexOf('/', StringComparison.Ordinal);
            if (slash > 0 && definitions.GetValueOrDefault(stored.Key[..slash]) is { } owner
                && SameRules(owner).Any(r => r.Key == stored.Key[(slash + 1)..])
                && !owners.Any(p => p.ClassIndex == stored.ClassIndex && p.Item.Index == owner.Index))
            {
                changed |= character.RemoveLevelChoice(stored, now);
            }
        }

        foreach (var pick in owners)
        {
            var definition = definitions[pick.Item.Index];
            var classIndex = pick.ClassIndex!;
            var classLevel = character.Classes.FirstOrDefault(c => c.ClassIndex == classIndex)?.Level ?? 0;
            foreach (var rule in SameRules(definition).Where(r => r.Level is null || r.Level <= classLevel))
            {
                var key = OptionChoiceRule.KeyFor(definition.Index, rule.Key);
                var value = Value(character, picks, pick, definition, rule.LinkedTo!);
                var stored = character.Choices.Where(c => c.ClassIndex == classIndex && c.Key == key).OrderBy(c => c.Level).ThenBy(c => c.CreatedAt).LastOrDefault();
                if (stored?.Selection.Selected.FirstOrDefault()?.Index == value?.Index)
                {
                    continue;
                }

                if (stored is not null)
                {
                    character.RemoveLevelChoice(stored, now);
                }

                changed = true;
                if (value is null)
                {
                    continue;
                }

                var level = rule.Level ?? pick.Level;
                var selection = new ChoiceSelection { Kind = rule.Kind.ToString(), Name = rule.Name, SetId = rule.SetId, Selected = [value] };
                character.RecordChoice(level, classIndex, key, selection, now);
                LevelChoiceAnswers.ApplyEffects(character, classIndex, new PlannedChoice(rule.ToRule(definition.Index, classIndex, null, level), 0, false, [], []), selection, [], now);
            }
        }

        return changed;
    }

    private static ChoiceItem? Value(Dnd5eCharacter character, IReadOnlyList<ActivePick> picks, ActivePick owner, OptionDefinition definition, ChoiceLink link)
    {
        if (!link.FromAbilityIncrease)
        {
            var key = OptionChoiceRule.KeyFor(definition.Index, link.Choice);
            return picks.FirstOrDefault(p => p.ClassIndex == owner.ClassIndex && p.Key == key)?.Item;
        }

        var taken = character.Choices.LastOrDefault(c => c.ClassIndex == owner.ClassIndex && c.Selection.Feat?.Index == definition.Index)?.Selection;
        var ability = taken?.Ability ?? (definition.AbilityIncrease?.From is [var only] ? only : null);
        return ability is null ? null : new ChoiceItem(ability, BreakdownLabels.Ability(ability));
    }
}
