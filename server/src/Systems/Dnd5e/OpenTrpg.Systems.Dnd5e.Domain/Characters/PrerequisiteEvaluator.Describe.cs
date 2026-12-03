using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class PrerequisiteEvaluator
{
    private static string Describe(OptionPrerequisites prerequisites, Func<string, string> name, string? classIndex)
    {
        var parts = new List<string>();
        if (prerequisites.MinLevel is { } minLevel)
        {
            parts.Add(classIndex is null ? string.Format(Strings.SheetPrereqDescLevel, minLevel) : string.Format(Strings.SheetPrereqDescClassLevel, minLevel, name(classIndex)));
        }

        if (prerequisites.CharacterLevel is { } characterLevel)
        {
            parts.Add(string.Format(Strings.SheetPrereqDescCharacterLevel, characterLevel));
        }

        if (prerequisites.PactBoon is { } pactBoon)
        {
            parts.Add(name(pactBoon));
        }

        if (prerequisites.Cantrip is { } cantrip)
        {
            parts.Add(string.Format(Strings.SheetPrereqDescCantrip, name(cantrip)));
        }

        parts.AddRange(prerequisites.Abilities.Where(a => Abilities.IsValid(a.Key)).Select(a => string.Format(Strings.SheetPrereqAbilityScore, BreakdownLabels.Ability(a.Key), a.Value)));
        if (prerequisites.Races.Count > 0)
        {
            parts.Add(string.Format(Strings.SheetPrereqDescRace, string.Join(Strings.SheetJoinOr, prerequisites.Races.Select(name))));
        }

        if (prerequisites.Sizes.Count > 0)
        {
            parts.Add(string.Format(Strings.SheetPrereqDescSize, string.Join(Strings.SheetJoinOr, prerequisites.Sizes.Select(SizeName))));
        }

        parts.AddRange(prerequisites.ArmorProficiencies.Select(a => string.Format(Strings.SheetPrereqDescProficiency, ProficiencyKeys.Describe(a))));
        parts.AddRange(prerequisites.WeaponProficiencies.Select(w => string.Format(Strings.SheetPrereqDescProficiency, ProficiencyKeys.Describe(w))));
        if (prerequisites.Spellcasting)
        {
            parts.Add(Strings.SheetPrereqDescSpellcasting);
        }

        if (prerequisites.Subclasses.Count > 0)
        {
            parts.Add(string.Format(Strings.SheetPrereqDescSubclass, string.Join(Strings.SheetJoinOr, prerequisites.Subclasses.Select(name))));
        }

        parts.AddRange(prerequisites.Options.Select(name));
        if (prerequisites.ClassFeature is not null || prerequisites.Classes.Count > 0)
        {
            parts.Add(ClassFeatureText(prerequisites, name));
        }

        if (prerequisites.SpellcastingAbilityMin is { } abilityMin)
        {
            parts.Add(string.Format(Strings.SheetPrereqDescSpellcastingAbility, abilityMin));
        }

        if (prerequisites.AnyOf.Count > 0)
        {
            parts.Add(string.Join(Strings.SheetJoinOr, prerequisites.AnyOf.Select(a => $"({Describe(a, name, classIndex)})")));
        }

        return string.Join(", ", parts);
    }

    private static string ClassFeatureText(OptionPrerequisites prerequisites, Func<string, string> name)
    {
        var classes = prerequisites.Classes.Count == 0 ? null : string.Join(Strings.SheetJoinOr, prerequisites.Classes.Select(name));
        return prerequisites.ClassFeature switch
        {
            ClassFeatures.Spellcasting => classes is null ? Strings.SheetPrereqFeatureSpellcasting : string.Format(Strings.SheetPrereqFeatureSpellcastingOf, classes),
            ClassFeatures.PactMagic => classes is null ? Strings.SheetPrereqFeaturePactMagic : string.Format(Strings.SheetPrereqFeaturePactMagicOf, classes),
            _ => string.Format(Strings.SheetPrereqLevelOf, classes),
        };
    }

    private static string SizeName(string size) => size switch
    {
        "tiny" => Strings.SheetSizeTiny,
        "small" => Strings.SheetSizeSmall,
        "medium" => Strings.SheetSizeMedium,
        "large" => Strings.SheetSizeLarge,
        "huge" => Strings.SheetSizeHuge,
        "gargantuan" => Strings.SheetSizeGargantuan,
        _ => size,
    };
}
