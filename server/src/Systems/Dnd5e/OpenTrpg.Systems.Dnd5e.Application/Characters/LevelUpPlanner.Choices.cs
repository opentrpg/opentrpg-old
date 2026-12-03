using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class LevelUpPlanner
{
    private sealed record ChoicesInput(
        Dnd5eCharacter Character,
        CharacterSheet Sheet,
        ClassDefinition Definition,
        string? CurrentSubclass,
        int NewLevel,
        int CharacterLevel,
        List<LevelChoiceRule> Rules,
        ClassLevel? ClassLevel,
        IReadOnlyList<SubclassDefinition> Subclasses,
        IReadOnlyList<ClassDefinition> AllClasses,
        IReadOnlySet<string> PendingPicks,
        IReadOnlyDictionary<string, IReadOnlyList<string>>? PendingChoices,
        IReadOnlyDictionary<string, IReadOnlySet<string>>? Own = null,
        string? Rest = null);

    private async Task<(List<PlannedChoice> Choices, IReadOnlyList<SpellDefinition> Spells)> PlanChoicesAsync(ChoicesInput input, CancellationToken cancellationToken)
    {
        var (character, sheet, definition, currentSubclass, newLevel, _, rules, classLevel, subclasses, allClasses, pendingPicks, pendingChoices, _, _) = input;
        var setIds = rules.Select(r => r.Kind == LevelChoiceKind.AsiOrFeat ? OptionSets.Feats : r.SetId).OfType<string>()
            .Concat(rules.SelectMany(r => r.AlsoFrom))
            .ToHashSet(StringComparer.Ordinal);
        if (setIds.Count > 0)
        {
            setIds.Add(OptionSets.PactBoons);
        }

        var options = (await catalog.ListOptionsBySetAsync(setIds, cancellationToken)).ToList();

        var loaded = options.Select(o => o.Index).ToHashSet(StringComparer.Ordinal);
        var named = rules.Where(r => r.SetId is not null && r.Kind is LevelChoiceKind.OptionSet or LevelChoiceKind.Custom)
            .SelectMany(r => r.From ?? [])
            .Select(NormalizeIndex)
            .Where(i => !loaded.Contains(i))
            .Distinct(StringComparer.Ordinal)
            .ToList();
        if (named.Count > 0)
        {
            options.AddRange(await catalog.ListOptionsByIndexAsync(named, cancellationToken));
        }

        var optionChoices = options.SelectMany(o => o.Choices).ToList();
        var subSets = optionChoices.Select(c => c.SetId).OfType<string>()
            .Concat(optionChoices.SelectMany(c => LevelChoiceJson.ParseStringList(c.AlsoFromJson) ?? []))
            .Where(id => !setIds.Contains(id))
            .ToHashSet(StringComparer.Ordinal);
        if (subSets.Count > 0)
        {
            var known = options.Select(o => o.Index).ToHashSet(StringComparer.Ordinal);
            options.AddRange((await catalog.ListOptionsBySetAsync(subSets, cancellationToken)).Where(o => !known.Contains(o.Index)));
        }

        var choiceKinds = rules.Select(r => r.Kind).Concat(optionChoices.Select(c => c.Kind)).ToHashSet();

        var prerequisites = options.Select(o => o.Prerequisites)
            .Concat(rules.Any(r => r.Kind == LevelChoiceKind.Subclass) ? subclasses.Select(s => s.Prerequisites) : [])
            .Where(p => !p.IsEmpty)
            .ToList();
        var needsSpells = choiceKinds.Any(k => k is LevelChoiceKind.CantripsKnown or LevelChoiceKind.SpellsKnown or LevelChoiceKind.SpellbookSpells or LevelChoiceKind.Custom)
            || prerequisites.Any(p => p.ReferencedSpells.Any());
        var spells = needsSpells
            ? await catalog.ListAllSpellsAsync(cancellationToken)
            : await catalog.ListSpellsByIndexAsync(character.Spells.Select(s => s.SpellIndex).Distinct(StringComparer.Ordinal).ToList(), cancellationToken);
        var skills = choiceKinds.Any(k => k is LevelChoiceKind.Skill or LevelChoiceKind.Expertise)
            ? await catalog.ListSkillsAsync(cancellationToken)
            : [];
        var weapons = choiceKinds.Contains(LevelChoiceKind.Weapon)
            ? (await catalog.SearchSrdItemsAsync(new ItemFilter(null, ItemCategory.Weapon.Key()), 0, MaxWeaponOptions, cancellationToken)).Items
            : [];
        var tools = choiceKinds.Contains(LevelChoiceKind.Tool) || rules.Any(r => r.Kind == LevelChoiceKind.Expertise && r.Filter.Tools.Count > 0)
            ? (await catalog.SearchSrdItemsAsync(new ItemFilter(null, ItemCategory.Tool.Key()), 0, MaxWeaponOptions, cancellationToken)).Items
            : [];
        var languages = choiceKinds.Contains(LevelChoiceKind.Language)
            ? await catalog.ListReferenceEntriesAsync(ReferenceEntry.Languages, cancellationToken)
            : [];
        var races = prerequisites.Any(p => p.ReferencedRaces.Any())
            ? (await catalog.ListRacesAsync(cancellationToken)).ToDictionary(r => r.Index, r => r.Name, StringComparer.Ordinal)
            : new Dictionary<string, string>(StringComparer.Ordinal);
        var names = await PrerequisiteNamesAsync(prerequisites, options, allClasses, cancellationToken);
        var size = prerequisites.Any(p => p.Sizes.Count > 0 || p.AnyOf.Any(a => a.Sizes.Count > 0)) && character.RaceIndex is { } raceIndex
            ? (await catalog.GetRaceAsync(raceIndex, cancellationToken))?.Size
            : null;

        var expertiseSubclasses = !rules.Any(r => r.Kind == LevelChoiceKind.Expertise) ? []
            : currentSubclass is { } current ? [current]
            : rules.Any(r => r.Kind == LevelChoiceKind.Subclass) ? subclasses.Select(s => s.Index).ToList()
            : new List<string>();
        var subclassLevels = expertiseSubclasses.Count > 0
            ? await catalog.ListSubclassLevelsAsync(expertiseSubclasses, cancellationToken)
            : [];

        var resourceNames = options.Any(o => o.Cost is not null)
            ? (await catalog.ListFeatureEffectsAsync(
                    character.Classes.Select(c => c.ClassIndex).Append(definition.Index).Distinct(StringComparer.Ordinal).ToList(),
                    character.Classes.Select(c => c.SubclassIndex).OfType<string>().Concat(subclasses.Select(s => s.Index)).Distinct(StringComparer.Ordinal).ToList(),
                    cancellationToken))
                .Select(f => f.Resource)
                .OfType<OptionResource>()
                .GroupBy(r => r.Key, StringComparer.Ordinal)
                .ToDictionary(g => g.Key, g => g.First().Name, StringComparer.Ordinal)
            : new Dictionary<string, string>(StringComparer.Ordinal);
        var context = new PlanContext(character, sheet, definition, newLevel, pendingPicks, options, spells, skills, subclasses, classLevel, races)
        {
            ResourceNames = resourceNames,
            PendingChoices = pendingChoices,
            SubclassLevels = subclassLevels,
            CurrentSubclass = currentSubclass,
            Names = names,
            Size = size,
            Weapons = weapons,
            Tools = tools,
            Languages = languages,
            IsPactClass = c => allClasses.FirstOrDefault(d => d.Index == c)?.IsPactCaster ?? false,
            CharacterLevel = input.CharacterLevel,
            Own = input.Own ?? new Dictionary<string, IReadOnlySet<string>>(StringComparer.Ordinal),
            Rest = input.Rest,
        };
        var choices = rules.Select(context.Plan).ToList();

        foreach (var parent in choices.Where(c => c.Rule.Kind is LevelChoiceKind.OptionSet or LevelChoiceKind.AsiOrFeat or LevelChoiceKind.Custom).ToList())
        {
            foreach (var option in parent.Options.Where(o => o.Definition is { ChoicesJson: not null }))
            {
                foreach (var sub in option.Definition!.Choices)
                {
                    var rule = sub.ToRule(option.Index, definition.Index, parent.Rule.SubclassIndex, newLevel);
                    var planned = context.Plan(rule);
                    choices.Add(planned with
                    {
                        Requires = new OptionRequirementDto(parent.Rule.Key, option.Index),
                        LinkedTo = planned.LinkedTo is { ChoiceKey: ChoiceLink.AbilityIncrease } link ? link with { ChoiceKey = parent.Rule.Key } : planned.LinkedTo,
                    });
                }
            }
        }

        return (choices, spells);
    }
}
