using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static partial class LevelChoiceAnswers
{
    public static ChoiceSelection? ResolvePicks(PlannedChoice choice, Answer answer)
    {
        var rule = choice.Rule;
        if (answer.Asi is not null || answer.Feat is not null)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharChoiceExpectsList, choice.ShownName));
        }

        if (answer.Replaced.Count > 0 && choice.Replace is null)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharChoiceNoReplace, choice.ShownName));
        }

        if (choice.Replace is { } replace && answer.Replaced.Count > replace.Count)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharChoiceReplaceAtMost, choice.ShownName, replace.Count));
        }

        var replaced = new List<ChoiceItem>();
        foreach (var index in answer.Replaced)
        {
            replaced.Add(choice.Known.FirstOrDefault(k => k.Index == index)
                ?? throw AppException.Validation("choices", string.Format(Strings.CharChoiceCannotReplaceNotOwned, index, choice.ShownName)));
        }

        if (answer.Selected.Distinct(StringComparer.Ordinal).Count() != answer.Selected.Count
            || answer.Replaced.Distinct(StringComparer.Ordinal).Count() != answer.Replaced.Count)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharChoiceRepeatsOption, choice.ShownName));
        }

        var expected = choice.Required + replaced.Count;
        if (answer.Selected.Count != expected)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharChoiceNeedsExactly, choice.ShownName, expected, (expected == 1 ? Strings.CharWordOption : Strings.CharWordOptions)));
        }

        var selected = new List<ChoiceItem>();
        foreach (var index in answer.Selected)
        {
            if (choice.FreeText)
            {
                if (index.Length > Dnd5eCharacter.IndexMaxLength)
                {
                    throw AppException.Validation("choices", string.Format(Strings.CharChoiceValueTooLong, choice.ShownName, Dnd5eCharacter.IndexMaxLength));
                }

                selected.Add(new ChoiceItem(index, index));
                continue;
            }

            var option = choice.Option(index)
                ?? throw AppException.Validation("choices", string.Format(Strings.CharChoiceNotAnOption, index, choice.ShownName));
            if (!option.Eligible)
            {
                throw AppException.Validation("choices", string.Format(Strings.CharOptionRequirementsNotMet, choice.Shown(option), option.Reason));
            }

            if (replaced.Any(r => r.Index == index))
            {
                throw AppException.Validation("choices", string.Format(Strings.CharChoiceCannotReplaceSelf, choice.Shown(option)));
            }

            selected.Add(new ChoiceItem(option.Index, option.Name));
        }

        if (selected.Any(s => choice.Fixed.Any(f => f.Index == s.Index)))
        {
            throw AppException.Validation("choices", string.Format(Strings.CharChoiceRepeatsOption, choice.ShownName));
        }

        selected.InsertRange(0, choice.FixedPending);
        return selected.Count == 0 && replaced.Count == 0
            ? null
            : new ChoiceSelection { Kind = rule.Kind.ToString(), Name = rule.Name, SetId = rule.SetId, Selected = selected, Replaced = replaced };
    }

    public static ChoiceSelection ResolveImprovement(CharacterSheet sheet, PlannedChoice choice, Answer answer)
    {
        var rule = choice.Rule;
        int Natural(string ability) => sheet.Breakdowns.TryGetValue($"ability.{ability}", out var breakdown)
            ? breakdown.Parts.Where(p => p.Source is not (BreakdownSources.Item or BreakdownSources.Override)).Sum(p => p.Value)
            : sheet.Abilities[ability].Score;

        void EnsureLimit(string ability, int amount)
        {
            var max = sheet.AbilityMaxScores.GetValueOrDefault(ability, SheetCalculator.ImprovementMaxScore);
            if (Natural(ability) + amount > max)
            {
                throw AppException.Validation("choices", string.Format(Strings.CharChoiceAsiCap, BreakdownLabels.Ability(ability), max));
            }
        }

        if (answer.Selected.Count > 0 || answer.Replaced.Count > 0 || (answer.Asi is null) == (answer.Feat is null))
        {
            throw AppException.Validation("choices", string.Format(Strings.CharChoiceAsiOrFeatShape, choice.ShownName));
        }

        if (answer.Asi is { } asi)
        {
            var increases = asi.Where(a => a.Value != 0).ToDictionary(a => a.Key, a => a.Value, StringComparer.Ordinal);
            if (increases.Keys.Any(a => !Abilities.IsValid(a)) || increases.Values.Any(v => v is < 1 or > 2) || increases.Values.Sum() != 2)
            {
                throw AppException.Validation("choices", Strings.CharChoiceAsiPoints);
            }

            foreach (var (ability, amount) in increases)
            {
                EnsureLimit(ability, amount);
            }

            return new ChoiceSelection { Kind = rule.Kind.ToString(), Name = rule.Name, Asi = increases };
        }

        var feat = choice.Option(answer.Feat!)
            ?? throw AppException.Validation("choices", string.Format(Strings.CharFeatUnavailable, answer.Feat));
        if (!feat.Eligible)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharOptionRequirementsNotMet, choice.Shown(feat), feat.Reason));
        }

        string? raised = null;
        if (feat.Definition?.AbilityIncrease is { } increase)
        {
            raised = answer.Ability ?? (increase.From.Count == 1 ? increase.From[0] : null);
            if (raised is null || !Abilities.IsValid(raised) || (increase.From.Count > 0 && !increase.From.Contains(raised, StringComparer.Ordinal)))
            {
                throw AppException.Validation("choices", string.Format(Strings.CharFeatPickAbility, choice.Shown(feat), (increase.From.Count == 0 ? Strings.CharWordAny : string.Join(", ", increase.From))));
            }

            EnsureLimit(raised, increase.Amount);
        }
        else if (answer.Ability is not null)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharFeatNoAbility, choice.Shown(feat)));
        }

        return new ChoiceSelection
        {
            Kind = rule.Kind.ToString(),
            Name = rule.Name,
            SetId = feat.Definition?.SetId ?? OptionSets.Feats,
            Feat = new ChoiceItem(feat.Index, feat.Name),
            Ability = raised,
            RemovedSavingThrows = OriginChoicesHandler.RemovedSavingThrowsOf(feat, answer.RemovedSavingThrows, choice.Shown(feat)),
        };
    }
}
