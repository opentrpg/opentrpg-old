using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class PrerequisiteEvaluator
{
    public static IReadOnlyList<string> Reasons(OptionPrerequisites prerequisites, PrerequisiteFacts facts)
    {
        ArgumentNullException.ThrowIfNull(prerequisites);
        ArgumentNullException.ThrowIfNull(facts);
        var character = facts.Character;
        var reasons = new List<string>();
        var detailed = facts.Detailed;

        if (prerequisites.MinLevel is { } minLevel && facts.ClassLevel < minLevel)
        {
            reasons.Add(facts.ClassIndex is null
                ? string.Format(Strings.SheetPrereqMinLevel, minLevel, (detailed ? string.Format(Strings.SheetPrereqSuffixHave, facts.ClassLevel) : string.Empty))
                : string.Format(Strings.SheetPrereqMinClassLevel, minLevel, facts.Name(facts.ClassIndex), (detailed ? string.Format(Strings.SheetPrereqSuffixRising, facts.ClassLevel) : string.Empty)));
        }

        if (prerequisites.CharacterLevel is { } characterLevel && facts.CharacterLevel < characterLevel)
        {
            reasons.Add(string.Format(Strings.SheetPrereqCharacterLevel, characterLevel, (detailed ? string.Format(Strings.SheetPrereqSuffixHave, facts.CharacterLevel) : string.Empty)));
        }

        if (prerequisites.PactBoon is { } pactBoon && !facts.Picks.Contains(pactBoon))
        {
            reasons.Add(!detailed ? string.Format(Strings.SheetPrereqPactBoon, facts.Name(pactBoon))
                : facts.CurrentPactBoon is null ? string.Format(Strings.SheetPrereqPactBoonNone, facts.Name(pactBoon))
                : string.Format(Strings.SheetPrereqPactBoonHave, facts.Name(pactBoon), facts.CurrentPactBoon));
        }

        if (prerequisites.Cantrip is { } cantrip && !Knows(facts, cantrip))
        {
            reasons.Add(string.Format(Strings.SheetPrereqCantrip, facts.Name(cantrip), (detailed ? Strings.SheetPrereqSuffixNotKnown : string.Empty)));
        }

        foreach (var (ability, minimum) in prerequisites.Abilities)
        {
            if (Abilities.IsValid(ability) && facts.ScoreOf(ability) < minimum)
            {
                reasons.Add(string.Format(Strings.SheetPrereqAbility, BreakdownLabels.Ability(ability), minimum, (detailed ? string.Format(Strings.SheetPrereqSuffixHave, facts.ScoreOf(ability)) : string.Empty)));
            }
        }

        if (prerequisites.Races.Count > 0 && (character.RaceIndex is null || !prerequisites.Races.Contains(character.RaceIndex, StringComparer.Ordinal)))
        {
            var required = string.Join(Strings.SheetJoinOr, prerequisites.Races.Select(facts.Name));
            reasons.Add(!detailed ? string.Format(Strings.SheetPrereqRace, required)
                : character.RaceIndex is null ? string.Format(Strings.SheetPrereqRaceNone, required)
                : string.Format(Strings.SheetPrereqRaceAre, required, facts.Name(character.RaceIndex)));
        }

        if (prerequisites.Sizes.Count > 0 && facts.Size is { Length: > 0 } size && !prerequisites.Sizes.Contains(size.ToLowerInvariant(), StringComparer.Ordinal))
        {
            reasons.Add(string.Format(Strings.SheetPrereqSize, string.Join(Strings.SheetJoinOr, prerequisites.Sizes.Select(SizeName)), (detailed ? string.Format(Strings.SheetPrereqSuffixAre, SizeName(size.ToLowerInvariant())) : string.Empty)));
        }

        var armorKeys = character.Proficiencies.Where(p => p.Type == ProficiencyType.Armor).Select(p => p.Key).ToList();
        foreach (var armor in prerequisites.ArmorProficiencies.Where(a => !ProficiencyKeys.HasArmor(armorKeys, a)))
        {
            reasons.Add(string.Format(Strings.SheetPrereqProficiency, ProficiencyKeys.Describe(armor), (detailed ? Strings.SheetPrereqSuffixNotHaveF : string.Empty)));
        }

        foreach (var weapon in prerequisites.WeaponProficiencies.Where(w => character.FindProficiency(ProficiencyType.Weapon, w) is null))
        {
            reasons.Add(string.Format(Strings.SheetPrereqProficiency, ProficiencyKeys.Describe(weapon), (detailed ? Strings.SheetPrereqSuffixNotHaveF : string.Empty)));
        }

        if (prerequisites.Spellcasting && character.Spells.Count == 0 && !facts.Sheet.Spellcasting.Any(c => c.MaxSpellLevel > 0))
        {
            reasons.Add(detailed ? Strings.SheetPrereqSpellcastingNone : Strings.SheetPrereqSpellcasting);
        }

        if (prerequisites.Subclasses.Count > 0 && !prerequisites.Subclasses.Any(s => HasSubclass(facts, s)))
        {
            reasons.Add(string.Format(Strings.SheetPrereqSubclass, string.Join(Strings.SheetJoinOr, prerequisites.Subclasses.Select(facts.Name))));
        }

        foreach (var option in prerequisites.Options.Where(o => !facts.Picks.Contains(o)))
        {
            reasons.Add(string.Format(Strings.SheetPrereqOption, facts.Name(option), (detailed ? Strings.SheetPrereqSuffixNotHaveM : string.Empty)));
        }

        if ((prerequisites.ClassFeature is not null || prerequisites.Classes.Count > 0) && !HasClassFeature(prerequisites, facts))
        {
            reasons.Add(string.Format(Strings.SheetPrereqClassFeature, ClassFeatureText(prerequisites, facts.Name)));
        }

        if (prerequisites.SpellcastingAbilityMin is { } abilityMin)
        {
            var best = facts.Sheet.Spellcasting
                .Where(c => prerequisites.Classes.Count == 0 || prerequisites.Classes.Contains(c.ClassIndex, StringComparer.Ordinal))
                .Where(c => Abilities.IsValid(c.Ability))
                .Select(c => facts.ScoreOf(c.Ability))
                .DefaultIfEmpty(0)
                .Max();
            if (best < abilityMin)
            {
                reasons.Add(string.Format(Strings.SheetPrereqSpellcastingAbility, abilityMin, (detailed ? best == 0 ? Strings.SheetPrereqSuffixNoCasting : string.Format(Strings.SheetPrereqSuffixHave, best) : string.Empty)));
            }
        }

        if (prerequisites.AnyOf.Count > 0 && !prerequisites.AnyOf.Any(a => Reasons(a, facts).Count == 0))
        {
            reasons.Add(string.Format(Strings.SheetPrereqAnyOf, string.Join("; ", prerequisites.AnyOf.Select(a => Describe(a, facts.Name, facts.ClassIndex)))));
        }

        return reasons;
    }
}
