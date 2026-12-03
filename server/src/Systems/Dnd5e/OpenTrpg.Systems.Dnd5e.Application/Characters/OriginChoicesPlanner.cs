using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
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

public sealed partial class OriginChoicesPlanner(
    ICatalogRepository catalog,
    ICharacterSheetService sheets,
    Campaigns.CampaignPointLimitsReader limits,
    LevelUpPlanner levelUp,
    IContentTextSource texts)
{
    public const string IncompleteCode = "origin-choices-incomplete";

    public const string ClassPrefix = "class.";

    public const string ClassSource = "class";

    public const int ClassLevel = 1;

    public const string StarterSource = "campaign";

    public async Task<bool> StarterFeatAllowedAsync(Dnd5eCharacter character, CancellationToken cancellationToken = default) =>
        character.TotalLevel <= 1 && (await limits.ForCampaignAsync(character.CampaignId, cancellationToken)).StarterFeats;

    public async Task<IReadOnlyList<PlannedOriginChoice>> PlanAsync(Dnd5eCharacter character, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(character);
        var race = character.RaceIndex is null ? null : await catalog.GetRaceAsync(character.RaceIndex, cancellationToken);
        var subrace = character.SubraceIndex is null ? null : (await catalog.ListSubracesByIndexAsync([character.SubraceIndex], cancellationToken)).FirstOrDefault();
        var background = character.BackgroundIndex is null ? null : (await catalog.ListBackgroundsByIndexAsync([character.BackgroundIndex], cancellationToken)).FirstOrDefault();

        var sources = new List<(string Prefix, string Source, RaceChoices Choices)>();
        if (race is not null)
        {
            sources.Add((OriginChoiceKeys.RacePrefix, BreakdownSources.Race, race.Choices));
        }

        if (subrace is not null && subrace.RaceIndex == character.RaceIndex)
        {
            sources.Add((OriginChoiceKeys.SubracePrefix, BreakdownSources.Subrace, subrace.Choices));
        }

        if (background is not null)
        {
            sources.Add((OriginChoiceKeys.BackgroundPrefix, BreakdownSources.Background, background.Choices));
        }

        var result = await PlanOriginAsync(character, race, sources, cancellationToken);
        if (await levelUp.BuildInitialClassAsync(character, new HashSet<string>(StringComparer.Ordinal), cancellationToken) is { } initial)
        {
            result.AddRange(initial.Choices.Select(c => ClassChoice(initial.Class.Index, c)));
        }

        return result;
    }

    private static PlannedOriginChoice ClassChoice(string classIndex, PlannedChoice choice) =>
        new(
            ClassPrefix + choice.Rule.Key,
            choice.Rule.Name,
            choice.Rule.Kind.ToString(),
            ClassSource,
            choice.Rule.Choose,
            choice.Required,
            null,
            choice.FreeText,
            choice.Note,
            choice.Options)
        {
            Class = choice,
            ClassIndex = classIndex,
            Requires = choice.Requires is { } requires ? requires with { ChoiceKey = ClassPrefix + requires.ChoiceKey } : null,
        };

    private async Task<List<PlannedOriginChoice>> PlanOriginAsync(
        Dnd5eCharacter character,
        RaceDefinition? race,
        List<(string Prefix, string Source, RaceChoices Choices)> sources,
        CancellationToken cancellationToken)
    {
        var starterAllowed = await StarterFeatAllowedAsync(character, cancellationToken);
        var starterAnswered = character.OriginChoice(OriginChoiceKeys.StarterFeat) is not null;
        if (sources.All(s => s.Choices.IsEmpty) && !starterAllowed && !starterAnswered)
        {
            return [];
        }

        var skills = await catalog.ListSkillsAsync(cancellationToken);
        var spells = sources.Any(s => s.Choices.Cantrip is not null) ? await catalog.ListAllSpellsAsync(cancellationToken) : [];
        var featSets = sources.Where(s => s.Choices.Feats is not null).Select(s => s.Choices.Feats!.SetId ?? OptionSets.Feats).ToList();
        if (starterAllowed || starterAnswered)
        {
            featSets.Add(OptionSets.Feats);
        }

        var feats = featSets.Count > 0 ? await catalog.ListOptionsBySetAsync(featSets.Distinct(StringComparer.Ordinal).ToList(), cancellationToken) : [];
        var sheet = feats.Count > 0 ? await sheets.CalculateAsync(character, cancellationToken) : null;
        var resolved = await texts.GetAsync(cancellationToken);
        var groups = new GroupContext(character, skills, await ToolsAsync(sources.Select(s => s.Choices).ToList(), cancellationToken), sources.Select(s => s.Choices).ToList(), resolved)
        {
            PrerequisiteName = (await PrerequisiteNames.LoadAsync(catalog, feats.Select(f => f.Prerequisites), [], cancellationToken)).In(resolved),
            ClassName = await CantripListNamesAsync(sources.Select(s => s.Choices.Cantrip?.SpellList), resolved, cancellationToken),
        };

        var result = new List<PlannedOriginChoice>();
        foreach (var (prefix, source, choices) in sources)
        {
            result.AddRange(Plan(character, prefix, source, choices, spells, feats, groups, sheet, race?.Size).Select(c => c with { Texts = resolved }));
        }

        var starters = feats.Where(f => f.Starter && f.SetId == OptionSets.Feats).ToList();
        if ((starterAllowed && starters.Count > 0) || starterAnswered)
        {
            var options = FeatOptions(character, OriginChoiceKeys.StarterFeat, starters, sheet, race?.Size, groups.PrerequisiteName);
            result.Add(new PlannedOriginChoice(
                OriginChoiceKeys.StarterFeat,
                Strings.CharOriginStarterFeatName,
                OriginChoiceKeys.FeatKind,
                StarterSource,
                1,
                0,
                null,
                false,
                starterAllowed
                    ? Strings.CharOriginStarterFeatOptional
                    : Strings.CharOriginStarterFeatNotAllowed,
                options)
            {
                Texts = resolved,
            });
        }

        return result;
    }

    public static IReadOnlyList<string> Missing(Dnd5eCharacter character, IReadOnlyList<PlannedOriginChoice> plan)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(plan);
        return plan
            .Where(c => c.Required > 0 && RequirementMet(character, c) && Answered(Stored(character, c)) < c.Required)
            .Select(c => c.Name)
            .ToList();
    }

    public static CharacterChoice? Stored(Dnd5eCharacter character, PlannedOriginChoice choice) =>
        choice.Class is { } planned
            ? LevelUpPlanner.InitialClassChoice(character, choice.ClassIndex!, planned.Rule.Key)
            : character.OriginChoice(choice.Key);

    public static bool RequirementMet(Dnd5eCharacter character, PlannedOriginChoice choice)
    {
        if (choice.Class?.Requires is not { } requires)
        {
            return true;
        }

        var parent = LevelUpPlanner.InitialClassChoice(character, choice.ClassIndex!, requires.ChoiceKey)?.Selection;
        return parent is not null && LevelUpPlanner.PickedIndexes(parent).Contains(requires.Index, StringComparer.Ordinal);
    }

    public async Task EnsureCompleteAsync(Dnd5eCharacter character, CancellationToken cancellationToken = default)
    {
        var missing = Missing(character, await PlanAsync(character, cancellationToken));
        if (missing.Count > 0)
        {
            throw AppException.Validation(
                "originChoices",
                string.Format(Strings.CharOriginChoicesMissing, string.Join(", ", missing.Select(m => $"«{m}»"))),
                IncompleteCode);
        }
    }
}
