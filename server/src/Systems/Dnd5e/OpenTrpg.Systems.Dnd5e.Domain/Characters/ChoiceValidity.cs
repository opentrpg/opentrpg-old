using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record InvalidChoice(string? ClassIndex, string Key, int Level, string Kind, string SetId, ChoiceItem Item, string Reason, string Code = InvalidChoiceCodes.Prerequisites)
{
    public string? LinkedParent { get; init; }

    public string? ShownName { get; init; }

    public ChoiceItem ShownItem => ShownName is null ? Item : Item with { Name = ShownName };

    public bool IsFeat => SetId == OptionSets.Feats || Kind is nameof(LevelChoiceKind.AsiOrFeat) or OriginChoiceKeys.FeatKind;
}

public static class InvalidChoiceCodes
{
    public const string Prerequisites = "prerequisites";

    public const string PackDisabled = "pack-disabled";

    public const string ContentRemoved = "content-removed";

    public const string ContentChanged = "content-changed";

    public const string LinkedChoiceChanged = "linked-choice-changed";

    public static string PackDisabledReason => Strings.SheetPackDisabledReason;

    public static string ContentRemovedReason => Strings.SheetContentRemovedReason;

    public static string ContentChangedReason => Strings.SheetContentChangedReason;

    public static string ContentUpdatedReason => Strings.SheetContentUpdatedReason;

    public static string LinkedChoiceChangedReason => Strings.SheetLinkedChoiceChangedReason;
}

public static partial class ChoiceValidity
{
    public static IReadOnlyList<InvalidChoice> Find(
        Dnd5eCharacter character,
        CharacterSheet sheet,
        Func<string, OptionDefinition?> findOption,
        Func<string, bool>? isEnabled = null,
        Func<string, string?>? optionName = null)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(sheet);
        ArgumentNullException.ThrowIfNull(findOption);

        var picks = character.ActivePicks();
        var snapshots = character.ContentSnapshots;
        var result = new List<InvalidChoice>();
        void Add(InvalidChoice invalid) => result.Add(invalid with { ShownName = optionName?.Invoke(invalid.Item.Index) });
        foreach (var pick in picks.Where(p => p.SetId is not null && p.Key != CharacterChoice.GrantedKey))
        {
            var stale = snapshots.Any(s => s.Covers(pick));
            if (findOption(pick.Item.Index) is not { } option)
            {
                if (stale)
                {
                    Add(Invalid(pick, InvalidChoiceCodes.ContentRemovedReason, InvalidChoiceCodes.ContentRemoved));
                }
                else if (isEnabled is not null)
                {
                    Add(Invalid(pick, InvalidChoiceCodes.PackDisabledReason, InvalidChoiceCodes.PackDisabled));
                }

                continue;
            }

            if (isEnabled is not null && !isEnabled(option.Source))
            {
                Add(Invalid(pick, InvalidChoiceCodes.PackDisabledReason, InvalidChoiceCodes.PackDisabled));
                continue;
            }

            if (stale)
            {
                Add(Invalid(pick, InvalidChoiceCodes.ContentChangedReason, InvalidChoiceCodes.ContentChanged));
                continue;
            }

            if (LinkedChange(pick, option, picks, findOption) is { } linked)
            {
                Add(linked);
                continue;
            }

            var ownKey = ChoiceEffects.PartKey(option.Index, pick.ClassIndex, pick.Key, pick.Level);
            var reason = WhyNot(option, character, sheet, pick.ClassIndex, picks.Select(p => p.Item.Index).ToHashSet(StringComparer.Ordinal), findOption, ownKey, optionName);
            if (reason is not null)
            {
                Add(new InvalidChoice(pick.ClassIndex, pick.Key, pick.Level, pick.Kind, pick.SetId!, pick.Item, reason));
            }
        }

        return result;
    }

    private static InvalidChoice Invalid(ActivePick pick, string reason, string code) =>
        new(pick.ClassIndex, pick.Key, pick.Level, pick.Kind, pick.SetId!, pick.Item, reason, code);

    public static string? WhyNot(
        OptionDefinition option,
        Dnd5eCharacter character,
        CharacterSheet sheet,
        string? classIndex,
        IReadOnlySet<string> picks,
        Func<string, OptionDefinition?> findOption,
        string? ownKey = null,
        Func<string, string?>? optionName = null)
    {
        ArgumentNullException.ThrowIfNull(option);
        return PrerequisiteEvaluator.WhyNot(option.Prerequisites, Facts(character, sheet, classIndex, picks, findOption, ownKey, optionName));
    }

    public static PrerequisiteFacts Facts(
        Dnd5eCharacter character,
        CharacterSheet sheet,
        string? classIndex,
        IReadOnlySet<string> picks,
        Func<string, OptionDefinition?> findOption,
        string? ownKey = null,
        Func<string, string?>? optionName = null)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(sheet);
        ArgumentNullException.ThrowIfNull(picks);
        ArgumentNullException.ThrowIfNull(findOption);

        var level = classIndex is null ? character.TotalLevel : character.Classes.FirstOrDefault(c => c.ClassIndex == classIndex)?.Level ?? 0;
        return new PrerequisiteFacts
        {
            Character = character,
            Sheet = sheet,
            ClassIndex = classIndex,
            ClassLevel = level,
            CharacterLevel = character.TotalLevel,
            Picks = picks,
            Score = ability =>
            {
                var own = ownKey is not null && sheet.Breakdowns.TryGetValue(OverrideFields.Ability(ability), out var breakdown)
                    ? breakdown.Parts.Where(p => p.Key == ownKey).Sum(p => p.Value)
                    : 0;
                return sheet.Abilities[ability].Score - own;
            },
            Name = index => optionName?.Invoke(index) ?? findOption(index)?.Name ?? (classIndex is not null && index == classIndex ? BreakdownLabels.Class(index) : index),
        };
    }
}
