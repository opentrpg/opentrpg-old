using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class GetLevelUpPlanHandler(Dnd5eCharacterLoader characters, LevelUpPlanner planner, IContentTextSource texts)
{
    public async Task<LevelUpPlanDto> HandleAsync(Guid currentUserId, Guid characterId, string? classIndex, CancellationToken cancellationToken = default)
    {
        var loaded = await characters.LoadAsync(characterId, currentUserId, cancellationToken);
        LevelUpRules.EnsureCanLevelUp(loaded, currentUserId);
        var plan = await planner.BuildAsync(loaded.Character, classIndex, new HashSet<string>(StringComparer.Ordinal), cancellationToken);
        return plan.ToDto(await texts.GetAsync(cancellationToken));
    }
}

public sealed class ApplyLevelUpHandler(
    Dnd5eCharacterLoader characters,
    LevelUpPlanner planner,
    InvalidChoicesPlanner invalidChoices,
    ICatalogRepository catalog,
    ICharacterSheetService sheets,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    Campaigns.CreationRulesChecker creationRules,
    IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> HandleAsync(Guid currentUserId, Guid characterId, LevelUpRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await characters.LoadAsync(characterId, currentUserId, cancellationToken);
        LevelUpRules.EnsureCanLevelUp(loaded, currentUserId);
        var character = loaded.Character;
        var now = clock.UtcNow;
        await ApplyAsync(character, request, now, cancellationToken);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, now, cancellationToken);
        await notifier.NotifyAsync(new CampaignEvent(Dnd5eEventTypes.LevelUpCompleted, character.CampaignId, character.Id, null, now), cancellationToken);
        return await sheets.BuildDetailAsync(character, cancellationToken);
    }

    public async Task ApplyAsync(Dnd5eCharacter character, LevelUpRequest request, DateTimeOffset now, CancellationToken cancellationToken)
    {
        await creationRules.EnsureHitPointModeAsync(character.CampaignId, character.HpMode, cancellationToken);
        var answers = LevelChoiceAnswers.Parse(request.Choices ?? []);
        var plan = await planner.BuildAsync(character, request.ClassIndex, LevelChoiceAnswers.PendingPicks(answers), cancellationToken, LevelChoiceAnswers.PendingChoices(answers));

        if (!plan.SelectedClass.Allowed)
        {
            throw AppException.Validation("classIndex", plan.SelectedClass.Reason ?? Strings.CharLevelUpNotAllowed);
        }

        if (request.HitPointsRolled < 1 || request.HitPointsRolled > plan.Class.HitDie)
        {
            throw AppException.Validation("hitPointsRolled", string.Format(Strings.CharLevelUpHitPointsRange, plan.Class.HitDie));
        }

        var resolved = Resolve(plan, answers);

        var oldMax = plan.Sheet.HitPointsMax;
        var classIndex = plan.Class.Index;

        if (plan.Replacements.Count > 0)
        {
            await invalidChoices.ApplyAsync(character, plan.Replacements, request.Choices ?? [], now, cancellationToken);
        }

        var entry = character.AdvanceClass(classIndex, now);
        if (plan.IsNew)
        {
            foreach (var (type, key) in MulticlassRules.ProficienciesFor(plan.Class.Multiclassing))
            {
                character.AddProficiency(type, key, ProficiencySource.Class);
            }
        }

        if (entry.Order > 0 && plan.Class.Multiclassing is { ProficienciesByLevel.Count: > 0 } growing)
        {
            foreach (var (_, gained) in growing.ProficienciesByLevel.Where(p => p.Key <= entry.Level))
            {
                foreach (var (list, type) in new[] { (gained.Armor, ProficiencyType.Armor), (gained.Weapons, ProficiencyType.Weapon), (gained.Tools, ProficiencyType.Tool) })
                {
                    foreach (var key in list)
                    {
                        character.AddProficiency(type, key, ProficiencySource.Class);
                    }
                }
            }
        }

        character.RecordChoice(
            entry.Level,
            classIndex,
            CharacterChoice.HitPointsKey,
            new ChoiceSelection { Kind = ChoiceSelection.HitPointsKind, Name = Strings.CharWordHitPoints, Roll = request.HitPointsRolled },
            now);
        if (character.HpMode == HpMode.Roll)
        {
            character.RaiseHitPointsMaxOverride(Math.Max(1, request.HitPointsRolled + plan.ConModifier));
        }

        foreach (var (choice, selection) in resolved)
        {
            character.RecordChoice(entry.Level, classIndex, choice.Rule.Key, selection, now);
        }

        await LevelChoiceAnswers.ApplyAllEffectsAsync(catalog, character, classIndex, resolved, [], now, cancellationToken);

        var sheet = await sheets.RecalculateAsync(character, cancellationToken);
        character.GainHitPoints(sheet.HitPointsMax - oldMax, sheet.HitPointsMax, now);

        if (sheet.PreparingClasses.Any(s => s.ClassIndex == classIndex))
        {
            character.RequireSpellPreparation(SpellPreparationReason.LevelUp, now);
        }
    }

    private static List<(PlannedChoice Choice, ChoiceSelection Selection)> Resolve(LevelUpPlan plan, Dictionary<string, LevelChoiceAnswers.Answer> answers)
    {
        var subclassChoice = plan.Choices.FirstOrDefault(c => c.Rule.Kind == LevelChoiceKind.Subclass);
        var subclass = plan.Entry?.SubclassIndex;
        if (subclassChoice is not null && answers.TryGetValue(subclassChoice.Rule.Key, out var subclassAnswer) && subclassAnswer.Selected.Count == 1)
        {
            subclass = subclassAnswer.Selected[0];
        }

        var result = new List<(PlannedChoice, ChoiceSelection)>();
        var used = plan.Replacements.Select(r => r.Choice.Rule.Key).ToHashSet(StringComparer.Ordinal);
        foreach (var choice in plan.Choices.Where(c => !InvalidChoicesPlanner.IsReplacement(c.Rule.Key)))
        {
            var rule = choice.Rule;
            if (rule.SubclassIndex is { } ruleSubclass && ruleSubclass != subclass)
            {
                continue;
            }

            if (choice.IsSame)
            {
                LinkedChoices.EnsureNotAnswered(choice, answers.ContainsKey(rule.Key));
                continue;
            }

            if (choice.Requires is { } requires
                && !(answers.TryGetValue(requires.ChoiceKey, out var parent) && (parent.Selected.Contains(requires.Index, StringComparer.Ordinal) || parent.Feat == requires.Index)))
            {
                used.Add(rule.Key);
                continue;
            }

            if (!answers.TryGetValue(rule.Key, out var answer))
            {
                if (choice.Required > 0)
                {
                    throw AppException.Validation("choices", string.Format(Strings.CharChoiceMissing, rule.Name));
                }

                if (choice.FixedPending.Count > 0 && LevelChoiceAnswers.ResolvePicks(choice, LevelChoiceAnswers.Empty(rule.Key)) is { } granted)
                {
                    result.Add((choice, granted));
                }

                continue;
            }

            used.Add(rule.Key);
            var selection = LevelChoiceAnswers.Resolve(plan.Sheet, choice, answer);
            LinkedChoices.Check(choice, selection, LinkedChoices.Answers(answers, LinkedChoices.Stored(plan.Character, plan.Class.Index)));

            if (selection is not null)
            {
                result.Add((choice, selection));
            }
        }

        if (answers.Keys.FirstOrDefault(k => !used.Contains(k)) is { } unknown)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharLevelUpChoiceUnknown, unknown));
        }

        LevelChoiceAnswers.EnsureOptionsPickedOnce(result, answers);
        return result;
    }
}
