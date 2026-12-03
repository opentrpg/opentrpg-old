using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private ClassCasting? ClassSpellcasting(string path, PackClassSpellcastingJson spellcasting)
    {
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

        var progression = spellcasting.Progression?.Trim().ToLowerInvariant();
        if (string.IsNullOrEmpty(progression))
        {
            AddError($"{path}.progression", Strings.PackRequiredField);
            progression = null;
        }
        else if (ClassSpellcastingInfo.Progressions.FirstOrDefault(p => string.Equals(p, progression, StringComparison.OrdinalIgnoreCase)) is { } canonical)
        {
            progression = canonical;
        }
        else
        {
            AddError($"{path}.progression", string.Format(Strings.PackAllowedValues, string.Join(", ", ClassSpellcastingInfo.Progressions)));
            progression = null;
        }

        var slots = new Dictionary<int, IReadOnlyList<int>>();
        if (spellcasting.Slots is { Count: > 0 } table)
        {
            if (progression is not (ClassSpellcastingInfo.Table or ClassSpellcastingInfo.Pact))
            {
                AddError($"{path}.slots", Strings.PackOnlyWithTableProgression);
            }

            slots = SlotTable($"{path}.slots", table);
        }
        else if (progression == ClassSpellcastingInfo.Table)
        {
            AddError($"{path}.slots", Strings.PackRequiredWithTable);
        }

        var preparation = spellcasting.Preparation?.Trim().ToLowerInvariant();
        if (preparation is not (null or ClassSpellcastingInfo.Prepared or ClassSpellcastingInfo.Known))
        {
            AddError($"{path}.preparation", Strings.PackPreparationInvalid);
            preparation = null;
        }

        var cantrips = KnownTable($"{path}.cantripsKnown", spellcasting.CantripsKnown, 10);
        var spells = KnownTable($"{path}.spellsKnown", spellcasting.SpellsKnown, 30);
        var ritualsOnly = progression == ClassSpellcastingInfo.RitualsOnly;
        if (ritualsOnly && preparation == ClassSpellcastingInfo.Prepared)
        {
            AddError($"{path}.preparation", Strings.PackRitualsOnlyNoPreparation);
        }

        preparation ??= spells is { Count: > 0 } || ritualsOnly ? ClassSpellcastingInfo.Known : ClassSpellcastingInfo.Prepared;
        if (preparation == ClassSpellcastingInfo.Known && spells is { Count: 0 } && !ritualsOnly)
        {
            AddError($"{path}.spellsKnown", Strings.PackKnownNeedsTable);
        }

        var withoutSlots = progression is ClassSpellcastingInfo.HitPoints or ClassSpellcastingInfo.RitualsOnly;
        Dictionary<int, int>? maxSpellLevels = null;
        if (spellcasting.MaxSpellLevel is { Count: > 0 } maxTable)
        {
            if (!withoutSlots)
            {
                AddError($"{path}.maxSpellLevel", Strings.PackOnlyWithHitPointsOrRituals);
            }

            maxSpellLevels = KnownTable($"{path}.maxSpellLevel", maxTable, ClassLevel.SpellSlotLevels);
        }
        else if (withoutSlots)
        {
            AddError($"{path}.maxSpellLevel", Strings.PackRequiredWithHitPointsAndRituals);
        }

        string? usesResource = null;
        List<int>? hitPointCost = null;
        if (progression == ClassSpellcastingInfo.HitPoints)
        {
            usesResource = Reference($"{path}.usesResource", spellcasting.UsesResource);
            if (usesResource is null && string.IsNullOrWhiteSpace(spellcasting.UsesResource))
            {
                AddError($"{path}.usesResource", Strings.PackRequiredWithHitPointsResource);
            }

            if (spellcasting.HitPointCost is not { Count: >= 1 and <= ClassLevel.SpellSlotLevels } cost)
            {
                AddError($"{path}.hitPointCost", Strings.PackRequiredWithHitPointsCosts);
            }
            else
            {
                hitPointCost = cost.Select((value, i) => RequiredInt($"{path}.hitPointCost[{i}]", value, 0, 999) ?? 0).ToList();
            }
        }
        else
        {
            if (spellcasting.UsesResource is not null)
            {
                AddError($"{path}.usesResource", Strings.PackOnlyWithHitPoints);
            }

            if (spellcasting.HitPointCost is not null)
            {
                AddError($"{path}.hitPointCost", Strings.PackOnlyWithHitPoints);
            }
        }

        string? preparedFormula = null;
        if (spellcasting.PreparedFormula is { } formula)
        {
            preparedFormula = formula.Trim();
            if (PreparedFormula.Problem(preparedFormula) is { } problem)
            {
                AddError($"{path}.preparedFormula", problem);
            }
            else if (preparation != ClassSpellcastingInfo.Prepared)
            {
                AddError($"{path}.preparedFormula", Strings.PackOnlyWithPrepared);
            }
        }

        var treatAsRitual = new List<string>();
        ForEachText($"{path}.treatAsRitual", spellcasting.TreatAsRitual, (itemPath, value) =>
        {
            if (Reference(itemPath, value) is { } spell && !treatAsRitual.Contains(spell))
            {
                treatAsRitual.Add(spell);
                _spellReferences.Add((itemPath, spell));
            }
        });

        var focus = NullableText($"{path}.focus", spellcasting.Focus, ShortTextMaxLength);
        return ability is null || progression is null || cantrips is null || spells is null
            ? null
            : new ClassCasting(ability, new ClassSpellcastingInfo(progression, preparation, spellcasting.Ritual ?? false, focus)
            {
                MaxSpellLevels = maxSpellLevels is { Count: > 0 } ? maxSpellLevels : null,
                UsesResource = usesResource,
                HitPointCost = hitPointCost,
                PreparedFormulaText = preparedFormula,
                TreatAsRitual = treatAsRitual.Count > 0 ? treatAsRitual : null,
            }, slots, cantrips, spells);
    }
}
