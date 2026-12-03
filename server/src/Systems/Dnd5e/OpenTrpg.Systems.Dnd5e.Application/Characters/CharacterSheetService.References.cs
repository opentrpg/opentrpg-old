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
    public async Task EnsureCatalogReferencesAsync(Dnd5eCharacter character, SheetEdit edit, CancellationToken cancellationToken = default)
    {
        static string? Effective(string? edited, string? current) =>
            edited is null ? current : edited.Trim() is { Length: > 0 } trimmed ? trimmed : null;

        var race = Effective(edit.RaceIndex, character.RaceIndex);
        if (race is not null && race != character.RaceIndex)
        {
            var definition = await catalog.GetRaceAsync(race, cancellationToken)
                ?? throw AppException.Validation("raceIndex", string.Format(Strings.CharSheetRaceUnknown, race));
            if (!scope.Allows(definition.Source))
            {
                throw AppException.Validation("raceIndex", string.Format(Strings.CharSheetRaceDisabled, race, DisabledPack));
            }
        }

        var subrace = edit.SubraceIndex is not null
            ? Effective(edit.SubraceIndex, null)
            : race == character.RaceIndex ? character.SubraceIndex : null;
        if (subrace is not null && (edit.SubraceIndex is not null || edit.RaceIndex is not null))
        {
            var subraces = await catalog.ListSubracesByIndexAsync([subrace], cancellationToken);
            if (subraces.Count == 0 || subraces[0].RaceIndex != race)
            {
                throw AppException.Validation("subraceIndex", string.Format(Strings.CharSheetSubraceUnknown, subrace));
            }

            if (subrace != character.SubraceIndex && !scope.Allows(subraces[0].Source))
            {
                throw AppException.Validation("subraceIndex", string.Format(Strings.CharSheetSubraceDisabled, subrace, DisabledPack));
            }
        }

        var background = Effective(edit.BackgroundIndex, character.BackgroundIndex);
        if (background is not null && background != character.BackgroundIndex)
        {
            var backgrounds = await catalog.ListBackgroundsByIndexAsync([background], cancellationToken);
            if (backgrounds.Count == 0)
            {
                throw AppException.Validation("backgroundIndex", string.Format(Strings.CharSheetBackgroundUnknown, background));
            }

            if (!scope.Allows(backgrounds[0].Source))
            {
                throw AppException.Validation("backgroundIndex", string.Format(Strings.CharSheetBackgroundDisabled, background, DisabledPack));
            }
        }

        if (edit.Classes is { Count: > 0 } classes)
        {
            var classIndexes = classes.Select(c => c.ClassIndex.Trim()).Distinct(StringComparer.Ordinal).ToList();
            var definitions = (await catalog.ListClassesByIndexAsync(classIndexes, cancellationToken)).ToDictionary(c => c.Index, StringComparer.Ordinal);
            if (classIndexes.FirstOrDefault(c => !definitions.ContainsKey(c)) is { } unknownClass)
            {
                throw AppException.Validation("classes", string.Format(Strings.CharSheetClassUnknown, unknownClass));
            }

            var currentClasses = character.Classes.Select(c => c.ClassIndex).ToHashSet(StringComparer.Ordinal);
            if (classIndexes.FirstOrDefault(c => !currentClasses.Contains(c) && !scope.Allows(definitions[c].Source)) is { } disabledClass)
            {
                var disabled = definitions[disabledClass];
                throw AppException.Validation("classes", string.Format(Strings.CharSheetClassDisabled, (await texts.GetAsync(cancellationToken)).Name(disabled.Source, disabled.LocalizedJson, disabled.Name), DisabledPack));
            }

            if (classes.FirstOrDefault(c => definitions[c.ClassIndex.Trim()].IsAuxiliary && c.Level > 1) is { } longAuxiliary)
            {
                throw AppException.Validation("classes", string.Format(Strings.CharSheetAuxiliaryOneLevel, SheetCatalog.NameOf(definitions[longAuxiliary.ClassIndex.Trim()], await texts.GetAsync(cancellationToken))));
            }

            if (definitions[classes[0].ClassIndex.Trim()].IsAuxiliary)
            {
                throw AppException.Validation("classes", string.Format(Strings.CharSheetAuxiliaryNotStarting, definitions[classes[0].ClassIndex.Trim()].Name));
            }

            var subclassIndexes = classes
                .Select(c => c.SubclassIndex?.Trim())
                .Where(s => !string.IsNullOrEmpty(s))
                .Cast<string>()
                .Distinct(StringComparer.Ordinal)
                .ToList();
            var subclasses = (await catalog.ListSubclassesByIndexAsync(subclassIndexes, cancellationToken)).ToDictionary(s => s.Index, StringComparer.Ordinal);
            foreach (var entry in classes)
            {
                var subclass = entry.SubclassIndex?.Trim();
                if (!string.IsNullOrEmpty(subclass)
                    && (!subclasses.TryGetValue(subclass, out var definition) || definition.ClassIndex != entry.ClassIndex.Trim()))
                {
                    throw AppException.Validation("classes", string.Format(Strings.CharSheetSubclassUnknown, subclass, entry.ClassIndex.Trim()));
                }

                if (!string.IsNullOrEmpty(subclass)
                    && !character.Classes.Any(c => c.SubclassIndex == subclass)
                    && !scope.Allows(subclasses[subclass].Source))
                {
                    throw AppException.Validation("classes", string.Format(Strings.CharSheetSubclassDisabled, subclass, DisabledPack));
                }
            }
        }

        if (edit.Spells is { Count: > 0 } spells)
        {
            var spellIndexes = spells.Select(s => s.SpellIndex.Trim()).Distinct(StringComparer.Ordinal).ToList();
            var definitions = (await catalog.ListSpellsByIndexAsync(spellIndexes, cancellationToken)).ToDictionary(s => s.Index, StringComparer.Ordinal);
            if (spellIndexes.FirstOrDefault(s => !definitions.ContainsKey(s)) is { } unknownSpell)
            {
                throw AppException.Validation("spells", string.Format(Strings.CharSpellNotInCatalog, unknownSpell));
            }

            var currentSpells = character.Spells.Select(s => s.SpellIndex).ToHashSet(StringComparer.Ordinal);
            if (spellIndexes.FirstOrDefault(s => !currentSpells.Contains(s) && !scope.Allows(definitions[s].Source)) is { } disabledSpell)
            {
                throw AppException.Validation("spells", string.Format(Strings.CharSheetSpellDisabled, disabledSpell, DisabledPack));
            }

            await EnsureClassesCastTheirSpellsAsync(character, edit, cancellationToken);
        }
    }
}
