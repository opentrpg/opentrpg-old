using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private List<string> Subraces(string path, List<PackSubraceJson?>? subraces, string? raceIndex, ContentPackRows rows)
    {
        var subraceIndexes = new List<string>();
        ForEach($"{path}.subraces", subraces, (subracePath, subrace) =>
        {
            var subraceIndex = Index($"{subracePath}.index", "subraces", subrace.Index);
            var subraceName = RequiredText($"{subracePath}.name", subrace.Name, NameMaxLength);
            var description = OptionalText($"{subracePath}.description", subrace.Description, LongTextMaxLength, TextKind.Rich);
            var bonuses = AbilityBonuses($"{subracePath}.abilityBonuses", subrace.AbilityBonuses);
            var subraceTraits = Traits($"{subracePath}.traits", subrace.Traits, rows, raceIndex: null, subraceIndex);
            var speed = OptionalInt($"{subracePath}.speed", subrace.Speed, 0, 200);
            var grants = OriginGrants($"{subracePath}.grants", subrace.Grants);
            var heightWeight = HeightWeight($"{subracePath}.heightWeight", subrace.HeightWeight);
            if (subraceIndex is null || raceIndex is null)
            {
                return;
            }

            subraceIndexes.Add(subraceIndex);
            rows.Subraces.Add(new SubraceDefinition
            {
                Index = subraceIndex,
                RaceIndex = raceIndex,
                Name = subraceName,
                LocalizedJson = Localized(subracePath, subrace, subrace.Localized),
                Description = description,
                AbilityBonusesJson = bonuses,
                TraitIndexes = subraceTraits,
                ChoicesJson = OriginChoices($"{subracePath}.choices", subrace.Choices),
                Resistances = DamageTypes($"{subracePath}.resistances", subrace.Resistances),
                Speed = speed,
                GrantsJson = grants,
                HeightWeightJson = heightWeight,
                ProvenanceJson = Provenance(subracePath, subrace.Provenance),
                Source = _id,
            });
        });
        return subraceIndexes;
    }

    private string? HeightWeight(string path, PackHeightWeightJson? table)
    {
        if (table is null)
        {
            return null;
        }

        var baseHeight = RequiredInt($"{path}.baseHeightInches", table.BaseHeightInches, HeightWeightTable.MinBase, HeightWeightTable.MaxBaseHeightInches);
        var baseWeight = RequiredInt($"{path}.baseWeightPounds", table.BaseWeightPounds, HeightWeightTable.MinBase, HeightWeightTable.MaxBaseWeightPounds);
        var heightModifier = HeightWeightModifier($"{path}.heightModifier", table.HeightModifier);
        var weightModifier = HeightWeightModifier($"{path}.weightModifier", table.WeightModifier);
        if (baseHeight is null || baseWeight is null || heightModifier is null || weightModifier is null)
        {
            return null;
        }

        return new HeightWeightTable(baseHeight.Value, heightModifier, baseWeight.Value, weightModifier).Normalize().ToJson();
    }

    private string? HeightWeightModifier(string path, string? modifier)
    {
        if (string.IsNullOrWhiteSpace(modifier))
        {
            AddError(path, Strings.PackRequiredField);
            return null;
        }

        if (!HeightWeightTable.IsValidModifier(modifier))
        {
            AddError(
                path,
                string.Format(Strings.PackDiceExpressionInvalid, HeightWeightTable.MaxDiceCount, HeightWeightTable.MaxDieSides, HeightWeightTable.MaxConstant));
            return null;
        }

        return modifier;
    }

    private string? OriginGrants(string path, PackGrantsJson? grants) =>
        grants is not null ? Grants(path, grants, origin: true) : null;

    private List<string> Traits(string path, List<PackTraitJson?>? traits, ContentPackRows rows, string? raceIndex, string? subraceIndex)
    {
        var indexes = new List<string>();
        ForEach(path, traits, (traitPath, trait) =>
        {
            if (trait.IsReference)
            {
                if (Reference(traitPath, trait.Index) is { } reference)
                {
                    indexes.Add(reference);
                    _sharedTraitReferences.Add((traitPath, reference));
                }
                else
                {
                    AddError(traitPath, Strings.PackTraitIndexOrFull);
                }

                return;
            }

            var index = Index($"{traitPath}.index", "traits", trait.Index);
            var name = RequiredText($"{traitPath}.name", trait.Name, NameMaxLength);
            var description = Paragraphs($"{traitPath}.description", trait.Description);
            var resource = Resource($"{traitPath}.resource", trait.Resource);
            var traitTriggers = Triggers($"{traitPath}.triggers", trait.Triggers);
            var traitCounters = Counters(traitPath, trait.Counters, trait.CounterSources, trait.CounterActions);
            if (index is null)
            {
                return;
            }

            indexes.Add(index);
            rows.Traits.Add(new TraitDefinition
            {
                Index = index,
                Name = name,
                LocalizedJson = Localized(traitPath, trait, trait.Localized),
                Description = description,
                RaceIndexes = raceIndex is null ? [] : [raceIndex],
                SubraceIndexes = subraceIndex is null ? [] : [subraceIndex],
                ResourceJson = resource,
                TriggersJson = traitTriggers,
                CountersJson = traitCounters,
                ProvenanceJson = Provenance(traitPath, trait.Provenance),
                Source = _id,
            });
        });
        return indexes;
    }

    private string AbilityBonuses(string path, List<PackAbilityBonusJson?>? bonuses)
    {
        var result = new List<AbilityBonus>();
        ForEach(path, bonuses, (bonusPath, bonus) =>
        {
            var ability = bonus.Ability?.Trim().ToLowerInvariant();
            var value = RequiredInt($"{bonusPath}.bonus", bonus.Bonus, -10, 10);
            if (string.IsNullOrEmpty(ability))
            {
                AddError($"{bonusPath}.ability", Strings.PackRequiredField);
            }
            else if (!Abilities.IsValid(ability))
            {
                AddError($"{bonusPath}.ability", Strings.PackAbilityUnknownHint);
            }
            else if (value is { } v)
            {
                result.Add(new AbilityBonus(ability, v));
            }
        });
        return JsonSerializer.Serialize(result, CamelCase);
    }
}
