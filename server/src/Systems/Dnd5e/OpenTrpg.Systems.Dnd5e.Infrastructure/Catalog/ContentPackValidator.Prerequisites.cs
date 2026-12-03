using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private Dictionary<string, object?> PrerequisitesObject(string path, PackPrerequisitesJson prerequisites, bool nested)
    {
        var minLevel = OptionalInt($"{path}.minLevel", prerequisites.MinLevel, 1, 20);
        var pactBoon = Reference($"{path}.pactBoon", prerequisites.PactBoon);
        if (pactBoon is not null)
        {
            _optionReferences.Add(($"{path}.pactBoon", null, pactBoon));
        }

        var cantrip = Reference($"{path}.cantrip", prerequisites.Cantrip);
        if (cantrip is not null)
        {
            _spellReferences.Add(($"{path}.cantrip", cantrip));
        }

        var abilities = new SortedDictionary<string, int>(StringComparer.Ordinal);
        foreach (var (key, value) in prerequisites.Abilities ?? [])
        {
            var ability = key.Trim().ToLowerInvariant();
            if (!Abilities.IsValid(ability))
            {
                AddError($"{path}.abilities.{key}", Strings.PackAbilityUnknownHint);
            }
            else if (RequiredInt($"{path}.abilities.{key}", value, 1, 30) is { } minimum)
            {
                abilities[ability] = minimum;
            }
        }

        var races = new List<string>();
        ForEachText($"{path}.races", prerequisites.Races, (racePath, race) =>
        {
            if (Reference(racePath, race) is { } index && !races.Contains(index))
            {
                races.Add(index);
                _raceReferences.Add((racePath, index));
            }
        });

        var armor = new List<string>();
        ForEachText($"{path}.proficiency.armor", prerequisites.Proficiency?.Armor, (armorPath, value) =>
        {
            if (ProficiencyKeys.NormalizeArmor(value) is { } key)
            {
                if (!armor.Contains(key))
                {
                    armor.Add(key);
                }
            }
            else
            {
                AddError(armorPath, Strings.PackArmorProficiencyUnknown);
            }
        });

        var weapon = new List<string>();
        ForEachText($"{path}.proficiency.weapon", prerequisites.Proficiency?.Weapon, (weaponPath, value) =>
        {
            if (Reference(weaponPath, ProficiencyKeys.NormalizeWeapon(value)) is { } key && !weapon.Contains(key))
            {
                weapon.Add(key);
            }
        });

        var spellcasting = prerequisites.Spellcasting == true;
        var result = new Dictionary<string, object?>(StringComparer.Ordinal)
        {
            ["minLevel"] = minLevel,
            ["pactBoon"] = pactBoon,
            ["cantrip"] = cantrip,
            ["abilities"] = abilities,
            ["races"] = races,
            ["proficiency"] = new { armor, weapon },
            ["spellcasting"] = spellcasting,
        };

        var subclasses = new List<string>();
        ForEachText($"{path}.subclasses", prerequisites.Subclasses, (subclassPath, value) =>
        {
            if (Reference(subclassPath, value) is { } index && !subclasses.Contains(index))
            {
                subclasses.Add(index);
                _subclassReferences.Add((subclassPath, index));
            }
        });

        var options = new List<string>();
        ForEachText($"{path}.options", prerequisites.Options, (optionPath, value) =>
        {
            if (Reference(optionPath, value) is { } index && !options.Contains(index))
            {
                options.Add(index);
                _optionReferences.Add((optionPath, null, index));
            }
        });

        var classes = new List<string>();
        ForEachText($"{path}.classes", prerequisites.Classes, (classPath, value) =>
        {
            if (Reference(classPath, value) is { } index && !classes.Contains(index))
            {
                classes.Add(index);
                _classReferences.Add((classPath, index));
            }
        });

        string? classFeature = null;
        if (prerequisites.ClassFeature?.Trim() is { Length: > 0 } feature)
        {
            if (ClassFeatures.All.Contains(feature))
            {
                classFeature = feature;
            }
            else
            {
                AddError($"{path}.classFeature", Strings.PackAllowedValuesSpellcasting);
            }
        }

        var sizes = new List<string>();
        ForEachText($"{path}.sizes", prerequisites.Sizes, (sizePath, value) =>
        {
            var size = value.ToLowerInvariant();
            if (!Sizes.Contains(size, StringComparer.OrdinalIgnoreCase))
            {
                AddError(sizePath, string.Format(Strings.PackSizeUnknown, string.Join(", ", Sizes.Select(z => z.ToLowerInvariant()))));
            }
            else if (!sizes.Contains(size))
            {
                sizes.Add(size);
            }
        });

        var anyOf = new List<object>();
        if (prerequisites.AnyOf is { } alternatives)
        {
            if (nested)
            {
                AddError($"{path}.anyOf", Strings.PackAnyOfNested);
            }
            else if (alternatives.Count < 2)
            {
                AddError($"{path}.anyOf", Strings.PackAnyOfNeedsTwo);
            }
            else
            {
                ForEach($"{path}.anyOf", alternatives, (alternativePath, alternative) => anyOf.Add(PrerequisitesObject(alternativePath, alternative, nested: true)));
            }
        }

        result["subclasses"] = subclasses;
        result["options"] = options;
        result["classes"] = classes;
        result["classFeature"] = classFeature;
        result["characterLevel"] = OptionalInt($"{path}.characterLevel", prerequisites.CharacterLevel, 1, 20);
        result["spellcastingAbilityMin"] = OptionalInt($"{path}.spellcastingAbilityMin", prerequisites.SpellcastingAbilityMin, 1, 30);
        result["sizes"] = sizes;
        result["anyOf"] = anyOf;
        return result;
    }
}
