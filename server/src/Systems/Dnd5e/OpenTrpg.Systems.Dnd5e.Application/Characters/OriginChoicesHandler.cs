using OpenTrpg.Core.Application.ContentPacks;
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

public sealed partial class OriginChoicesHandler(
    Dnd5eCharacterLoader loader,
    OriginChoicesPlanner planner,
    LevelUpPlanner levelUp,
    ICatalogRepository catalog,
    ICharacterSheetService sheets,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IContentTextSource texts,
    IDateTimeProvider clock)
{
    public const string StarterFeatNotAllowedCode = "starter-feat-not-allowed";

    public async Task<OriginChoicesDto> GetAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        if (!loaded.Character.CanViewSheet(currentUserId, loaded.IsDm))
        {
            throw AppException.Forbidden(Strings.CharOriginViewForbidden);
        }

        return OriginChoicesPlanner.ToDto(loaded.Character, await planner.PlanAsync(loaded.Character, cancellationToken), await texts.GetAsync(cancellationToken));
    }

    public async Task<OriginChoicesDto> SaveAsync(Guid currentUserId, Guid characterId, SaveOriginChoicesRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        if (!character.CanViewSheet(currentUserId, loaded.IsDm))
        {
            throw AppException.Forbidden(Strings.CharOriginChangeForbidden);
        }

        if (!loaded.IsDm && character.Status != CharacterStatus.Draft)
        {
            throw AppException.Conflict(Strings.CharOriginActiveDmOnly);
        }

        var now = clock.UtcNow;
        await ApplyAsync(character, request, now, cancellationToken);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, now, cancellationToken);
        return OriginChoicesPlanner.ToDto(character, await planner.PlanAsync(character, cancellationToken), await texts.GetAsync(cancellationToken));
    }

    public async Task ApplyAsync(Dnd5eCharacter character, SaveOriginChoicesRequest request, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var plan = await planner.PlanAsync(character, cancellationToken);
        var resolved = new List<(PlannedOriginChoice Choice, ChoiceSelection? Selection)>();
        var seen = new HashSet<string>(StringComparer.Ordinal);
        var classAnswers = new List<LevelUpChoiceAnswer>();
        foreach (var answer in (request.Choices ?? []).Where(a => !IsStaleInstead(a.Key!.Trim(), plan)))
        {
            var key = answer.Key!.Trim();
            if (!seen.Add(key))
            {
                throw AppException.Validation("choices", string.Format(Strings.CharChoiceDuplicate, key));
            }

            if (key.StartsWith(OriginChoicesPlanner.ClassPrefix, StringComparison.Ordinal))
            {
                classAnswers.Add(answer with { Key = key[OriginChoicesPlanner.ClassPrefix.Length..] });
                continue;
            }

            var choice = plan.FirstOrDefault(c => c.Key == key)
                ?? throw AppException.Validation(
                    "choices",
                    key == OriginChoiceKeys.StarterFeat
                        ? Strings.CharOriginStarterFeatLevelOne
                        : string.Format(Strings.CharOriginChoiceNotForOrigin, key),
                    key == OriginChoiceKeys.StarterFeat ? StarterFeatNotAllowedCode : null);
            var selection = Resolve(choice, answer);
            if (selection is not null && key == OriginChoiceKeys.StarterFeat && !await planner.StarterFeatAllowedAsync(character, cancellationToken))
            {
                throw AppException.Validation("choices", Strings.CharOriginStarterFeatLevelOne, StarterFeatNotAllowedCode);
            }

            resolved.Add((choice, selection));
        }

        EnsurePickedOnce(resolved);
        character.RemoveOriginChoices(k => IsStaleInstead(k, plan));
        var replacedFeats = resolved
            .Select(r => character.OriginChoice(r.Choice.Key)?.Selection.Feat?.Index)
            .OfType<string>()
            .ToList();
        foreach (var (choice, selection) in resolved)
        {
            if (selection is null)
            {
                character.RemoveOriginChoices(k => k == choice.Key);
            }
            else
            {
                character.RecordOriginChoice(choice.Key, selection, now);
            }
        }

        if (replacedFeats.Count > 0 || resolved.Any(r => r.Selection?.Feat is not null))
        {
            await ChoiceGrants.ApplyAsync(catalog, character, replacedFeats, now, cancellationToken);
        }

        if (classAnswers.Count > 0)
        {
            await ApplyClassAsync(character, classAnswers, now, cancellationToken);
        }

        await sheets.RecalculateAsync(character, cancellationToken);
    }

    private async Task ApplyClassAsync(Dnd5eCharacter character, List<LevelUpChoiceAnswer> classAnswers, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var answers = LevelChoiceAnswers.Parse(classAnswers);
        var plan = await levelUp.BuildInitialClassAsync(character, LevelChoiceAnswers.PendingPicks(answers), cancellationToken, LevelChoiceAnswers.PendingChoices(answers))
            ?? throw AppException.Validation("choices", string.Format(Strings.CharOriginChoiceNotForClass, OriginChoicesPlanner.ClassPrefix, answers.Keys.First()));
        var classIndex = plan.Class.Index;
        var level = OriginChoicesPlanner.ClassLevel;

        bool Picked(OptionRequirementDto requires) =>
            answers.TryGetValue(requires.ChoiceKey, out var parent)
                ? parent.Selected.Contains(requires.Index, StringComparer.Ordinal) || parent.Feat == requires.Index
                : LevelUpPlanner.InitialClassChoice(character, classIndex, requires.ChoiceKey)?.Selection is { } stored
                    && LevelUpPlanner.PickedIndexes(stored).Contains(requires.Index, StringComparer.Ordinal);

        var resolved = new List<(PlannedChoice Choice, ChoiceSelection Selection)>();
        var removed = new List<string>();
        foreach (var answer in answers.Values)
        {
            var choice = plan.Choices.FirstOrDefault(c => c.Rule.Key == answer.Key)
                ?? throw AppException.Validation("choices", string.Format(Strings.CharOriginChoiceNotForClass, OriginChoicesPlanner.ClassPrefix, answer.Key));
            if (answer.Replaced.Count > 0)
            {
                throw AppException.Validation("choices", string.Format(Strings.CharOriginNoReplaceAtCreation, choice.ShownName));
            }

            LinkedChoices.EnsureNotAnswered(choice, true);
            var empty = answer.Selected.Count == 0 && answer.Feat is null && answer.Asi is null;
            if (!empty && choice.Requires is { } requires && !Picked(requires))
            {
                throw AppException.Validation("choices", string.Format(Strings.CharOriginRequiresChoice, choice.ShownName, requires.Index, OriginChoicesPlanner.ClassPrefix, requires.ChoiceKey));
            }

            var selection = empty ? null : LevelChoiceAnswers.Resolve(plan.Sheet, choice, answer);
            LinkedChoices.Check(choice, selection, LinkedChoices.Answers(answers, LinkedChoices.Stored(character, classIndex)));
            if (LevelUpPlanner.InitialClassChoice(character, classIndex, choice.Rule.Key) is { } old && character.RemoveLevelChoice(old, now))
            {
                removed.AddRange(OptionIndexes(old.Selection));
            }

            if (selection is not null)
            {
                resolved.Add((choice, selection));
            }
        }

        AddFixedPending(plan.Choices, answers, resolved, Picked);
        LevelChoiceAnswers.EnsureOptionsPickedOnce(resolved, answers);
        foreach (var (choice, selection) in resolved)
        {
            character.RecordChoice(level, classIndex, choice.Rule.Key, selection, now);
        }

        foreach (var nested in plan.Choices.Where(c => c.Requires is not null))
        {
            var parent = LevelUpPlanner.InitialClassChoice(character, classIndex, nested.Requires!.ChoiceKey)?.Selection;
            var stillPicked = parent is not null && LevelUpPlanner.PickedIndexes(parent).Contains(nested.Requires.Index, StringComparer.Ordinal);
            if (!stillPicked && character.LevelChoice(classIndex, level, nested.Rule.Key) is { } stale && character.RemoveLevelChoice(stale, now))
            {
                removed.AddRange(OptionIndexes(stale.Selection));
            }
        }

        await LevelChoiceAnswers.ApplyAllEffectsAsync(catalog, character, classIndex, resolved, removed, now, cancellationToken);
    }
}
