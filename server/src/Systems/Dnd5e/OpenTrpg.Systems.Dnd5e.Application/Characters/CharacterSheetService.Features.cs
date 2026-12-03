using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class CharacterSheetService
{
    private static List<CharacterFeatDto> Feats(Dnd5eCharacter character, CharacterSheet sheet, SheetCatalog sheetCatalog, IReadOnlyList<CharacterResourceDto> resources)
    {
        var picks = character.ActivePicks().Select(p => p.Item.Index).ToHashSet(StringComparer.Ordinal);
        return character.Choices
            .Where(c => c.Selection.Feat is not null)
            .OrderBy(c => c.CreatedAt)
            .ThenBy(c => c.Level)
            .Select(c =>
            {
                var definition = sheetCatalog.Option(c.Selection.Feat!.Index);
                var dto = CharacterFeatDto.From(c, definition);
                if (definition is null)
                {
                    return dto;
                }

                var ownLabel = c.ClassIndex is null ? ChoiceEffects.OriginLabel(definition.Name, c.Key) : ChoiceEffects.Label(definition.Name, c.Level);
                var facts = ChoiceValidity.Facts(character, sheet, c.ClassIndex, picks, sheetCatalog.Option, ownLabel);
                return dto with
                {
                    Requirements = Dnd5eRequirements.FromPrerequisites(definition.Prerequisites, definition.PrerequisitesText, facts),
                    Uses = Dnd5eRequirements.UsesOf(resources, ResourceSourceKinds.Feat, definition.Index),
                };
            })
            .ToList();
    }

    private async Task<List<CharacterFeatureDto>> FeaturesAsync(
        Dnd5eCharacter character,
        SheetCatalog sheetCatalog,
        IReadOnlyList<CharacterResourceDto> resources,
        CancellationToken cancellationToken)
    {
        var result = new List<CharacterFeatureDto>();
        foreach (var entry in character.OrderedClasses)
        {
            if (sheetCatalog.Class(entry.ClassIndex) is not { } definition)
            {
                continue;
            }

            var className = BreakdownLabels.Class(entry.ClassIndex) is { } label && label != entry.ClassIndex ? label : definition.Name;
            var subclass = sheetCatalog.Subclass(entry.SubclassIndex);
            var levels = await catalog.ListClassLevelsAsync(entry.ClassIndex, cancellationToken);
            var subclassLevels = subclass is null ? [] : await catalog.ListSubclassLevelsAsync([subclass.Index], cancellationToken);
            var features = (await catalog.ListFeaturesByClassAsync(entry.ClassIndex, cancellationToken))
                .GroupBy(f => f.Index, StringComparer.Ordinal)
                .ToDictionary(g => g.Key, g => g.First(), StringComparer.Ordinal);
            var listed = levels.SelectMany(l => l.FeatureIndexes.Select(index => (l.Level, Index: index, Subclass: (SubclassDefinition?)null)))
                .Concat(subclassLevels.SelectMany(l => l.FeatureIndexes.Select(index => (l.Level, Index: index, Subclass: subclass))))
                .OrderBy(f => f.Level)
                .ThenBy(f => f.Subclass is null ? 0 : 1);
            var seen = new HashSet<string>(StringComparer.Ordinal);
            foreach (var (level, index, owner) in listed)
            {
                if (!features.TryGetValue(index, out var feature) || !seen.Add(index))
                {
                    continue;
                }

                result.Add(new CharacterFeatureDto(
                    feature.Index,
                    feature.Name,
                    entry.ClassIndex,
                    className,
                    owner?.Index,
                    owner?.Name,
                    level,
                    feature.Source)
                {
                    Requirements = [Dnd5eRequirements.Level(level, entry.Level, className, owner?.Name)],
                    Trigger = ElementConditions.Trigger(feature.Trigger),
                    Uses = level <= entry.Level ? Dnd5eRequirements.UsesOf(resources, ResourceSourceKinds.Feature, feature.Index) : null,
                });
            }
        }

        return result;
    }
}
