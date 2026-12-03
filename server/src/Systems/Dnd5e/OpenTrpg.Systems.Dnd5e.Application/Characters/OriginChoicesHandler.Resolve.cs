using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Campaigns;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class OriginChoicesHandler
{
    private static IEnumerable<string> OptionIndexes(ChoiceSelection selection) =>
        selection.SetId is null && selection.Feat is null ? [] : LevelUpPlanner.PickedIndexes(selection);

    private static void AddFixedPending(
        IReadOnlyList<PlannedChoice> choices,
        Dictionary<string, LevelChoiceAnswers.Answer> answers,
        List<(PlannedChoice Choice, ChoiceSelection Selection)> resolved,
        Func<OptionRequirementDto, bool> picked)
    {
        foreach (var choice in choices.Where(c => c.FixedPending.Count > 0 && !answers.ContainsKey(c.Rule.Key) && (c.Requires is null || picked(c.Requires))))
        {
            if (LevelChoiceAnswers.ResolvePicks(choice, LevelChoiceAnswers.Empty(choice.Rule.Key)) is { } granted)
            {
                answers[choice.Rule.Key] = LevelChoiceAnswers.Empty(choice.Rule.Key);
                resolved.Add((choice, granted));
            }
        }
    }

    private static bool IsStaleInstead(string key, IReadOnlyList<PlannedOriginChoice> plan) =>
        key.EndsWith(OriginChoiceKeys.InsteadSuffix, StringComparison.Ordinal) && plan.All(c => c.Key != key);

    private static void EnsurePickedOnce(IEnumerable<(PlannedOriginChoice Choice, ChoiceSelection? Selection)> resolved)
    {
        var picked = new HashSet<(string, string)>();
        foreach (var (choice, selection) in resolved.Where(r => r.Choice.Kind is OriginChoiceKeys.SkillKind or OriginChoiceKeys.ToolKind or OriginChoiceKeys.LanguageKind))
        {
            foreach (var item in selection?.Selected ?? [])
            {
                if (!picked.Add((choice.Kind, item.Index.ToLowerInvariant())))
                {
                    throw AppException.Validation("choices", string.Format(Strings.CharChoicePickedInTwoChoices, item.Name));
                }
            }
        }
    }

    private static ChoiceSelection? Resolve(PlannedOriginChoice choice, LevelUpChoiceAnswer answer)
    {
        var selected = answer.Selected;
        if (selected.ValueKind is JsonValueKind.Undefined or JsonValueKind.Null
            || (selected.ValueKind == JsonValueKind.Array && selected.GetArrayLength() == 0))
        {
            return null;
        }

        if (choice.Choose == 0 && choice.Kind != OriginChoiceKeys.FeatKind)
        {
            return null;
        }

        if (choice.Kind == OriginChoiceKeys.FeatKind)
        {
            return ResolveFeat(choice, selected);
        }

        if (selected.ValueKind != JsonValueKind.Array)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharChoiceExpectsList, choice.ShownName));
        }

        var picks = new List<string>();
        foreach (var element in selected.EnumerateArray())
        {
            if (element.ValueKind != JsonValueKind.String || string.IsNullOrWhiteSpace(element.GetString()))
            {
                throw AppException.Validation("choices", string.Format(Strings.CharChoiceOnlyTextsNamed, choice.ShownName));
            }

            picks.Add(element.GetString()!.Trim());
        }

        if (picks.Distinct(StringComparer.OrdinalIgnoreCase).Count() != picks.Count)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharChoiceRepeatsOption, choice.ShownName));
        }

        if (choice.Kind == OriginChoiceKeys.LanguageKind && picks.Count > choice.Choose)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharChoiceAtMost, choice.ShownName, choice.Choose, (choice.Choose == 1 ? Strings.CharWordOption : Strings.CharWordOptions)));
        }

        if (choice.Kind != OriginChoiceKeys.LanguageKind && picks.Count != choice.Choose)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharChoiceNeedsExactly, choice.ShownName, choice.Choose, (choice.Choose == 1 ? Strings.CharWordOption : Strings.CharWordOptions)));
        }

        var items = new List<ChoiceItem>();
        foreach (var pick in picks)
        {
            var option = choice.Option(pick) ?? choice.Options.FirstOrDefault(o => string.Equals(o.Index, pick, StringComparison.OrdinalIgnoreCase));
            if (option is null)
            {
                if (!choice.FreeText)
                {
                    throw AppException.Validation("choices", string.Format(Strings.CharChoiceNotAnOption, pick, choice.ShownName));
                }

                if (pick.Length > Dnd5eCharacter.IndexMaxLength)
                {
                    throw AppException.Validation("choices", string.Format(Strings.CharChoiceValueTooLong, choice.ShownName, Dnd5eCharacter.IndexMaxLength));
                }

                items.Add(new ChoiceItem(pick, pick));
                continue;
            }

            if (!option.Eligible)
            {
                throw AppException.Validation("choices", string.Format(Strings.CharOriginOptionNotPickable, choice.Shown(option), option.Reason));
            }

            items.Add(new ChoiceItem(option.Index, option.Name));
        }

        return new ChoiceSelection
        {
            Kind = choice.Kind,
            Name = choice.Name,
            Selected = items,
            Asi = choice.Kind == OriginChoiceKeys.AbilityBonusKind ? items.ToDictionary(i => i.Index, _ => choice.Amount ?? 1, StringComparer.Ordinal) : null,
        };
    }
}
