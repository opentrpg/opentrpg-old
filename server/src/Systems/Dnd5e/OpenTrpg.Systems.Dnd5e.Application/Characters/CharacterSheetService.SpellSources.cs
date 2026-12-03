using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class CharacterSheetService
{
    private async Task EnsureClassesCastTheirSpellsAsync(Dnd5eCharacter character, SheetEdit edit, CancellationToken cancellationToken)
    {
        var classes = edit.Classes?.Select(c => new ClassEntry(c.ClassIndex.Trim(), c.SubclassIndex?.Trim(), c.Level)).ToList()
            ?? character.Classes.Select(c => new ClassEntry(c.ClassIndex, c.SubclassIndex, c.Level)).ToList();
        var held = character.Spells.Select(s => (s.SpellIndex, s.ClassIndex)).ToHashSet();
        var casting = (edit.Spells ?? [])
            .Where(s => !held.Contains((s.SpellIndex.Trim(), s.ClassIndex.Trim())))
            .Select(s => s.ClassIndex.Trim())
            .Where(c => classes.Any(entry => entry.ClassIndex == c))
            .Distinct(StringComparer.Ordinal)
            .ToList();
        if (casting.Count == 0)
        {
            return;
        }

        var definitions = await catalog.ListClassesByIndexAsync(casting, cancellationToken);
        var levels = await catalog.ListClassLevelsByClassAsync(casting, cancellationToken);
        var subclassIndexes = classes.Select(c => c.SubclassIndex).OfType<string>().Where(s => s.Length > 0).Distinct(StringComparer.Ordinal).ToList();
        var subclasses = (await catalog.ListSubclassesByIndexAsync(subclassIndexes, cancellationToken)).ToDictionary(s => s.Index, StringComparer.Ordinal);
        var resolved = await texts.GetAsync(cancellationToken);
        foreach (var definition in definitions)
        {
            var entry = classes.First(c => c.ClassIndex == definition.Index);
            var info = ClassInfo.From(definition, levels)
                .WithSubclassSpellcasting(entry.SubclassIndex is { } subclass ? subclasses.GetValueOrDefault(subclass)?.Spellcasting : null);
            if (info.SpellcastingAbility is not null && !info.CastsAt(entry.Level))
            {
                throw AppException.Validation(
                    "spells",
                    string.Format(Strings.CharSheetSpellsClassCastsLater, SheetCatalog.NameOf(definition, resolved), info.SpellcastingFromLevel, entry.Level));
            }
        }
    }
}
