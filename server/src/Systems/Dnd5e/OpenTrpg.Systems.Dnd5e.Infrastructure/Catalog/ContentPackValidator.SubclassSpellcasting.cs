using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private SubclassSpellcasting? SubclassSpellcasting(string path, PackSubclassSpellcastingJson spellcasting, string classIndex)
    {
        var valid = true;
        if (_casterClasses.Contains(classIndex) && !_cantripOnlyClasses.Contains(classIndex))
        {
            AddError(path, string.Format(Strings.PackSubclassSpellcastingCaster, classIndex));
            valid = false;
        }

        int? level = null;
        if (string.IsNullOrWhiteSpace(spellcasting.Progression))
        {
            AddError($"{path}.progression", Strings.PackRequiredField);
        }
        else if ((level = Domain.Catalog.SubclassSpellcasting.LevelOf(spellcasting.Progression)) is null)
        {
            AddError($"{path}.progression", string.Format(Strings.PackAllowedValues, string.Join(", ", Domain.Catalog.SubclassSpellcasting.Progressions)));
        }

        var ability = spellcasting.Ability?.Trim().ToLowerInvariant();
        if (string.IsNullOrEmpty(ability))
        {
            AddError($"{path}.ability", Strings.PackRequiredField);
        }
        else if (!Abilities.IsValid(ability))
        {
            AddError($"{path}.ability", string.Format(Strings.PackAbilityUnknownAllowed, string.Join(", ", Abilities.All)));
            ability = null;
        }

        var fromLevel = OptionalInt($"{path}.fromLevel", spellcasting.FromLevel, 1, 20);
        var spellList = spellcasting.SpellList?.Trim().ToLowerInvariant();
        if (string.IsNullOrEmpty(spellList))
        {
            AddError($"{path}.spellList", Strings.PackRequiredField);
        }
        else if (!_classes.ContainsKey(spellList))
        {
            AddError($"{path}.spellList", Strings.PackMustBeCatalogClass);
            spellList = null;
        }

        var cantrips = KnownTable($"{path}.cantripsKnown", spellcasting.CantripsKnown, 10);
        var spells = KnownTable($"{path}.spellsKnown", spellcasting.SpellsKnown, 30);
        var progression = spellcasting.Progression?.Trim().ToLowerInvariant();
        IReadOnlyDictionary<int, IReadOnlyList<int>> slots = new Dictionary<int, IReadOnlyList<int>>();
        if (spellcasting.Slots is { Count: > 0 } table)
        {
            if (progression is not (Domain.Catalog.SubclassSpellcasting.Table or Domain.Catalog.SubclassSpellcasting.Pact))
            {
                AddError($"{path}.slots", Strings.PackOnlyWithTableOrPact);
            }

            slots = SlotTable($"{path}.slots", table);
        }
        else if (progression == Domain.Catalog.SubclassSpellcasting.Table)
        {
            AddError($"{path}.slots", Strings.PackRequiredWithTable);
            valid = false;
        }

        return valid && level is not null && !string.IsNullOrEmpty(ability) && !string.IsNullOrEmpty(spellList) && cantrips is not null && spells is not null
            && (spellcasting.FromLevel is null || fromLevel is not null)
            ? new SubclassSpellcasting(level.Value, ability, fromLevel ?? 1, spellList, cantrips, spells)
            {
                IsPact = progression == Domain.Catalog.SubclassSpellcasting.Pact,
                Slots = slots,
            }
            : null;
    }
}
