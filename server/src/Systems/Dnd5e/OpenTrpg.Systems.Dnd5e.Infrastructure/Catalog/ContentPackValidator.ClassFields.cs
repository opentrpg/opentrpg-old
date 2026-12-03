using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private int? SpellbookStartingSpells(string path, PackClassJson definition, bool caster)
    {
        if (definition.Spellbook is not { } spellbook)
        {
            return null;
        }

        if (!caster)
        {
            AddError($"{path}.spellbook", Strings.PackOnlyForCasters);
            return null;
        }

        return RequiredInt($"{path}.spellbook.startingSpells", spellbook.StartingSpells, 1, 20);
    }

    private (string? Prerequisites, string? Text) AuxiliaryFields(string path, PackClassJson definition, bool auxiliary)
    {
        string? auxiliaryPrerequisites = null;
        string? auxiliaryText = null;
        if (auxiliary)
        {
            auxiliaryPrerequisites = Prerequisites($"{path}.prerequisites", definition.Prerequisites);
            auxiliaryText = PrerequisitesText($"{path}.prerequisitesText", definition.PrerequisitesText, ClassDefinition.PrerequisitesTextMaxLength);
            foreach (var (field, present) in new[]
                     {
                         ("spellcasting", definition.Spellcasting is not null),
                         ("spellcastingAbility", definition.SpellcastingAbility is not null),
                         ("subclasses", definition.Subclasses is { Count: > 0 }),
                         ("subclassLevel", definition.SubclassLevel is not null),
                         ("multiclassing.prerequisites", definition.Multiclassing?.Prerequisites is { Count: > 0 }),
                     })
            {
                if (present)
                {
                    AddError($"{path}.{field}", Strings.PackNotAllowedInAuxiliaryLevel);
                }
            }
        }
        else
        {
            foreach (var (field, present) in new[]
                     {
                         ("prerequisites", definition.Prerequisites is not null),
                         ("prerequisitesText", definition.PrerequisitesText is not null),
                         ("countsAsCasterLevel", definition.CountsAsCasterLevel is not null),
                     })
            {
                if (present)
                {
                    AddError($"{path}.{field}", Strings.PackOnlyWithAuxiliary);
                }
            }
        }

        return (auxiliaryPrerequisites, auxiliaryText);
    }

    private List<string> ClassResources(string path, PackClassJson definition, Dictionary<int, Dictionary<string, JsonElement>> classSpecific)
    {
        var resources = new List<string>();
        ForEach($"{path}.resources", definition.Resources, (resourcePath, resource) =>
        {
            var max = resource.Max;
            if (max is { ValueKind: JsonValueKind.String } text && text.GetString() is { } formula
                && formula.StartsWith("classSpecific:", StringComparison.Ordinal))
            {
                var key = formula["classSpecific:".Length..];
                var byLevel = classSpecific
                    .Where(l => l.Value.TryGetValue(key, out var value) && value.ValueKind == JsonValueKind.Number && value.TryGetInt32(out _))
                    .ToDictionary(l => l.Key.ToString(CultureInfo.InvariantCulture), l => l.Value[key].GetInt32());
                if (byLevel.Count == 0)
                {
                    AddError($"{resourcePath}.max", string.Format(Strings.PackClassSpecificKeyMissing, key));
                    return;
                }

                max = JsonSerializer.SerializeToElement(new { byLevel });
            }

            if (Resource(resourcePath, resource.ToResource(max)) is { } json)
            {
                resources.Add(json);
            }
        });

        return resources;
    }

    private List<object> SaveDcs(string path, PackClassJson definition)
    {
        var saveDcs = new List<object>();
        ForEach($"{path}.saveDc", definition.SaveDc, (dcPath, dc) =>
        {
            var dcName = RequiredText($"{dcPath}.name", dc.Name, ClassSaveDc.NameMaxLength);
            var dcAbility = dc.Ability?.Trim().ToLowerInvariant();
            if (string.IsNullOrEmpty(dcAbility))
            {
                AddError($"{dcPath}.ability", Strings.PackRequiredField);
            }
            else if (!Abilities.IsValid(dcAbility))
            {
                AddError($"{dcPath}.ability", Strings.PackAbilityUnknownHint);
            }
            else if (dcName is not null)
            {
                saveDcs.Add(new { name = dcName, ability = dcAbility, localized = Nested(dcPath, dc, dc.Localized) });
            }
        });

        return saveDcs;
    }

    private readonly record struct SpellcastingTableInfo(string Ability, string Multiclass, string Preparation);

    private static readonly IReadOnlyList<string> MulticlassSpellcastingValues =
        [ClassSpellcastingInfo.Full, ClassSpellcastingInfo.Half, ClassSpellcastingInfo.Third, ClassSpellcastingInfo.Pact, "none"];

    private SpellcastingTableInfo? SpellcastingTable(string path, PackClassJson definition)
    {
        if (definition.SpellcastingAbility is null)
        {
            if (definition.MulticlassSpellcasting is not null)
            {
                AddError($"{path}.multiclassSpellcasting", Strings.PackOnlyWithSpellcastingAbility);
            }

            if (definition.SpellPreparation is not null)
            {
                AddError($"{path}.spellPreparation", Strings.PackOnlyWithSpellcastingAbility);
            }

            return null;
        }

        if (definition.Spellcasting is not null)
        {
            AddError($"{path}.spellcastingAbility", Strings.PackSpellcastingConflict);
            return null;
        }

        var ability = definition.SpellcastingAbility.Trim().ToLowerInvariant();
        if (!Abilities.IsValid(ability))
        {
            AddError($"{path}.spellcastingAbility", string.Format(Strings.PackAbilityUnknownAllowed, string.Join(", ", Abilities.All)));
            return null;
        }

        var multiclass = definition.MulticlassSpellcasting?.Trim().ToLowerInvariant();
        if (multiclass is null)
        {
            AddError($"{path}.multiclassSpellcasting", Strings.PackRequiredField);
            return null;
        }

        if (!MulticlassSpellcastingValues.Contains(multiclass))
        {
            AddError($"{path}.multiclassSpellcasting", string.Format(Strings.PackAllowedValues, string.Join(", ", MulticlassSpellcastingValues)));
            return null;
        }

        var preparation = definition.SpellPreparation?.Trim().ToLowerInvariant();
        if (preparation is null)
        {
            AddError($"{path}.spellPreparation", Strings.PackRequiredField);
            return null;
        }

        if (preparation is not (ClassSpellcastingInfo.Prepared or ClassSpellcastingInfo.Known))
        {
            AddError($"{path}.spellPreparation", string.Format(Strings.PackAllowedValues, string.Join(", ", ClassSpellcastingInfo.Prepared, ClassSpellcastingInfo.Known)));
            return null;
        }

        return new SpellcastingTableInfo(ability, multiclass, preparation);
    }
}
