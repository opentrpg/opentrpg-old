using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class PrerequisiteEvaluator
{
    public static IReadOnlyList<PrerequisiteCheck> Checks(OptionPrerequisites prerequisites, PrerequisiteFacts facts)
    {
        ArgumentNullException.ThrowIfNull(prerequisites);
        ArgumentNullException.ThrowIfNull(facts);
        var character = facts.Character;
        var checks = new List<PrerequisiteCheck>();

        if (prerequisites.MinLevel is { } minLevel)
        {
            checks.Add(new(
                facts.ClassIndex is null ? string.Format(Strings.SheetPrereqCheckLevel, minLevel) : string.Format(Strings.SheetPrereqCheckClassLevel, minLevel, facts.Name(facts.ClassIndex)),
                facts.ClassLevel >= minLevel,
                string.Format(Strings.SheetPrereqHave, facts.ClassLevel)));
        }

        if (prerequisites.CharacterLevel is { } characterLevel)
        {
            checks.Add(new(string.Format(Strings.SheetPrereqCheckCharacterLevel, characterLevel), facts.CharacterLevel >= characterLevel, string.Format(Strings.SheetPrereqHave, facts.CharacterLevel)));
        }

        if (prerequisites.PactBoon is { } pactBoon)
        {
            checks.Add(new(
                string.Format(Strings.SheetPrereqQuoted, facts.Name(pactBoon)),
                facts.Picks.Contains(pactBoon),
                facts.CurrentPactBoon is null ? Strings.SheetPrereqNoPactBoon : string.Format(Strings.SheetPrereqHave, facts.CurrentPactBoon)));
        }

        if (prerequisites.Cantrip is { } cantrip)
        {
            checks.Add(new(string.Format(Strings.SheetPrereqCheckKnow, facts.Name(cantrip)), Knows(facts, cantrip), Strings.SheetPrereqNotKnown));
        }

        foreach (var (ability, minimum) in prerequisites.Abilities.Where(a => Abilities.IsValid(a.Key)))
        {
            checks.Add(new(string.Format(Strings.SheetPrereqAbilityScore, BreakdownLabels.Ability(ability), minimum), facts.ScoreOf(ability) >= minimum, string.Format(Strings.SheetPrereqHave, facts.ScoreOf(ability))));
        }

        if (prerequisites.Races.Count > 0)
        {
            checks.Add(new(
                string.Format(Strings.SheetPrereqCheckRace, string.Join(Strings.SheetJoinOr, prerequisites.Races.Select(facts.Name))),
                character.RaceIndex is not null && prerequisites.Races.Contains(character.RaceIndex, StringComparer.Ordinal),
                character.RaceIndex is null ? Strings.SheetPrereqNoRace : string.Format(Strings.SheetPrereqYouAre, facts.Name(character.RaceIndex))));
        }

        if (prerequisites.Sizes.Count > 0)
        {
            var size = facts.Size is { Length: > 0 } known ? known.ToLowerInvariant() : null;
            checks.Add(new(
                string.Format(Strings.SheetPrereqCheckSize, string.Join(Strings.SheetJoinOr, prerequisites.Sizes.Select(SizeName))),
                size is null || prerequisites.Sizes.Contains(size, StringComparer.Ordinal),
                size is null ? null : string.Format(Strings.SheetPrereqYouAre, SizeName(size))));
        }

        var armorKeys = character.Proficiencies.Where(p => p.Type == ProficiencyType.Armor).Select(p => p.Key).ToList();
        foreach (var armor in prerequisites.ArmorProficiencies)
        {
            checks.Add(new(string.Format(Strings.SheetPrereqCheckProficiency, ProficiencyKeys.Describe(armor)), ProficiencyKeys.HasArmor(armorKeys, armor), Strings.SheetPrereqNotHaveF));
        }

        foreach (var weapon in prerequisites.WeaponProficiencies)
        {
            checks.Add(new(string.Format(Strings.SheetPrereqCheckProficiency, ProficiencyKeys.Describe(weapon)), character.FindProficiency(ProficiencyType.Weapon, weapon) is not null, Strings.SheetPrereqNotHaveF));
        }

        if (prerequisites.Spellcasting)
        {
            checks.Add(new(
                Strings.SheetPrereqCheckSpellcasting,
                character.Spells.Count > 0 || facts.Sheet.Spellcasting.Any(c => c.MaxSpellLevel > 0),
                Strings.SheetPrereqNoCasting));
        }

        if (prerequisites.Subclasses.Count > 0)
        {
            checks.Add(new(
                string.Format(Strings.SheetPrereqCheckSubclass, string.Join(Strings.SheetJoinOr, prerequisites.Subclasses.Select(facts.Name))),
                prerequisites.Subclasses.Any(s => HasSubclass(facts, s)),
                Strings.SheetPrereqNotHaveF));
        }

        foreach (var option in prerequisites.Options)
        {
            checks.Add(new(string.Format(Strings.SheetPrereqCheckHave, facts.Name(option)), facts.Picks.Contains(option), Strings.SheetPrereqNotHaveM));
        }

        if (prerequisites.ClassFeature is not null || prerequisites.Classes.Count > 0)
        {
            var text = ClassFeatureText(prerequisites, facts.Name);
            checks.Add(new(char.ToUpperInvariant(text[0]) + text[1..], HasClassFeature(prerequisites, facts), Strings.SheetPrereqNotHaveM));
        }

        if (prerequisites.SpellcastingAbilityMin is { } abilityMin)
        {
            var best = facts.Sheet.Spellcasting
                .Where(c => prerequisites.Classes.Count == 0 || prerequisites.Classes.Contains(c.ClassIndex, StringComparer.Ordinal))
                .Where(c => Abilities.IsValid(c.Ability))
                .Select(c => facts.ScoreOf(c.Ability))
                .DefaultIfEmpty(0)
                .Max();
            checks.Add(new(string.Format(Strings.SheetPrereqCheckSpellcastingAbility, abilityMin), best >= abilityMin, best == 0 ? Strings.SheetPrereqNoCasting : string.Format(Strings.SheetPrereqHave, best)));
        }

        if (prerequisites.AnyOf.Count > 0)
        {
            var alternatives = prerequisites.AnyOf.Select(a => (Text: Describe(a, facts.Name, facts.ClassIndex), Checks: Checks(a, facts))).ToList();
            var label = string.Join(Strings.SheetJoinOr, alternatives.Select(a => a.Text));
            var missing = alternatives
                .SelectMany(a => a.Checks.Where(c => !c.Met && c.Have is not null).Select(c => $"{c.Label}: {char.ToLowerInvariant(c.Have![0])}{c.Have[1..]}"))
                .Distinct(StringComparer.Ordinal)
                .ToList();
            checks.Add(new(
                char.ToUpperInvariant(label[0]) + label[1..],
                alternatives.Any(a => a.Checks.All(c => c.Met)),
                missing.Count == 0 ? null : string.Join("; ", missing)));
        }

        return checks;
    }
}
