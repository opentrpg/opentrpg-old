using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void Race(string path, PackRaceJson race, ContentPackRows rows)
    {
        if (race.Extends is not null)
        {
            RaceExtension(path, race, rows);
            return;
        }

        var index = Index($"{path}.index", "races", race.Index);
        var name = RequiredText($"{path}.name", race.Name, NameMaxLength);
        var speed = RequiredInt($"{path}.speed", race.Speed, 0, 200);

        var size = RequiredText($"{path}.size", race.Size, ShortTextMaxLength);
        if (size.Length > 0)
        {
            var known = Sizes.FirstOrDefault(s => string.Equals(s, size, StringComparison.OrdinalIgnoreCase));
            if (known is null)
            {
                AddError($"{path}.size", string.Format(Strings.PackSizeUnknown, string.Join(", ", Sizes)));
            }
            else
            {
                size = known;
            }
        }

        var traitIndexes = Traits($"{path}.traits", race.Traits, rows, index, subraceIndex: null);
        var subraceIndexes = Subraces(path, race.Subraces, index, rows);

        var definition = new RaceDefinition
        {
            Index = index ?? string.Empty,
            Name = name,
            LocalizedNamesJson = LocalizedNames($"{path}.localizedNames", race.LocalizedNames),
            Speed = speed ?? 0,
            Size = size,
            AbilityBonusesJson = AbilityBonuses($"{path}.abilityBonuses", race.AbilityBonuses),
            TraitIndexes = traitIndexes,
            Languages = TextList($"{path}.languages", race.Languages, 50, ShortTextMaxLength),
            Age = OptionalText($"{path}.age", race.Age, LongTextMaxLength, TextKind.Rich),
            Alignment = OptionalText($"{path}.alignment", race.Alignment, LongTextMaxLength, TextKind.Rich),
            SizeDescription = OptionalText($"{path}.sizeDescription", race.SizeDescription, LongTextMaxLength, TextKind.Rich),
            SubraceIndexes = subraceIndexes,
            ChoicesJson = OriginChoices($"{path}.choices", race.Choices),
            Resistances = DamageTypes($"{path}.resistances", race.Resistances),
            GrantsJson = OriginGrants($"{path}.grants", race.Grants),
            HeightWeightJson = HeightWeight($"{path}.heightWeight", race.HeightWeight),
            ProvenanceJson = Provenance(path, race.Provenance),
            Source = _id,
        };

        if (index is not null)
        {
            rows.Races.Add(definition);
        }
    }

    private void RaceExtension(string path, PackRaceJson race, ContentPackRows rows)
    {
        var raceIndex = race.Extends?.Trim();
        if (string.IsNullOrEmpty(raceIndex))
        {
            AddError($"{path}.extends", Strings.PackExtendsRaceIndex);
            raceIndex = null;
        }
        else if (_context.Races is null || !_context.Races.TryGetValue(raceIndex, out var source))
        {
            AddError($"{path}.extends", string.Format(Strings.PackExtendsRaceNotFound, raceIndex));
            raceIndex = null;
        }
        else if (source == _id)
        {
            AddError($"{path}.extends", string.Format(Strings.PackExtendsOwnRace, raceIndex));
            raceIndex = null;
        }
        else if (rows.RaceExtensions.Any(e => e.RaceIndex == raceIndex))
        {
            AddError($"{path}.extends", string.Format(Strings.PackRaceExtendedTwice, raceIndex));
            raceIndex = null;
        }

        foreach (var (field, present) in new[]
                 {
                     ("speed", race.Speed is not null),
                     ("size", race.Size is not null),
                     ("localizedNames", race.LocalizedNames is not null),
                     ("abilityBonuses", race.AbilityBonuses is not null),
                     ("languages", race.Languages is not null),
                     ("provenance", race.Provenance is not null),
                 })
        {
            if (present)
            {
                AddError($"{path}.{field}", Strings.PackNotAllowedWithRaceExtends);
            }
        }

        var traitIndexes = Traits($"{path}.traits", race.Traits, rows, raceIndex, subraceIndex: null);
        Subraces(path, race.Subraces, raceIndex, rows);
        var grants = OriginGrants($"{path}.grants", race.Grants);
        var heightWeight = HeightWeight($"{path}.heightWeight", race.HeightWeight);
        if (raceIndex is null)
        {
            return;
        }

        rows.RaceExtensions.Add(new RaceExtensionDefinition
        {
            Id = RaceExtensionDefinition.IdFor(_id, raceIndex),
            RaceIndex = raceIndex,
            TraitIndexes = traitIndexes,
            GrantsJson = grants,
            HeightWeightJson = heightWeight,
            Source = _id,
        });
    }
}
