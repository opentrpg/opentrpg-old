using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class CharacterSheetService
{
    private static List<CharacterSpellDto> SpellDtos(Dnd5eCharacter character, SheetCatalog sheetCatalog, IReadOnlyList<InvalidChoice> notices, CharacterSheet sheet)
    {
        return character.Spells
            .Select(s => (Spell: s, Definition: sheetCatalog.Spell(s.SpellIndex)))
            .OrderBy(s => s.Definition?.Level ?? int.MaxValue)
            .ThenBy(s => s.Definition?.Name ?? s.Spell.SpellIndex, StringComparer.Ordinal)
            .ThenBy(s => s.Spell.ClassIndex, StringComparer.Ordinal)
            .Select(s => new CharacterSpellDto(
                s.Spell.Id,
                s.Spell.SpellIndex,
                s.Spell.ClassIndex,
                s.Spell.IsPrepared,
                s.Spell.AlwaysPrepared,
                s.Definition?.Name,
                s.Definition?.Level,
                Missing(notices, ContentSnapshot.SpellsType, s.Spell.SpellIndex, s.Definition is null),
                s.Definition?.Category.ToString())
            {
                Concentration = s.Definition?.IsConcentration ?? false,
                Ritual = s.Definition?.IsRitual ?? false,
                AtWill = sheet.IsAtWill(s.Spell.ClassIndex, s.Spell.SpellIndex),
                Trigger = ElementConditions.Trigger(s.Definition?.Trigger),
                Requirements = Dnd5eRequirements.Spell(s.Definition, s.Spell, sheet),
            })
            .ToList();
    }
}
