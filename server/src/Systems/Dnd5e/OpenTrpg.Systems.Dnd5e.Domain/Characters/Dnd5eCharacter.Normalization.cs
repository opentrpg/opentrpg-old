using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    private void Touch(DateTimeOffset now) => Character.Touch(now);

    private static string? NormalizeOptional(string value, int maxLength, string label)
    {
        var trimmed = value.Trim();
        if (trimmed.Length > maxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetValueTooLong, label, maxLength));
        }

        return trimmed.Length == 0 ? null : trimmed;
    }

    private static string RequireIndex(string? value, string label)
    {
        var trimmed = (value ?? string.Empty).Trim();
        if (trimmed.Length is 0 or > IndexMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetIndexLength, label, IndexMaxLength));
        }

        return trimmed;
    }

    private static string NormalizePersonality(string value, string label, int maxLength)
    {
        var text = value.Trim();
        if (text.Length > maxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetLabelTooLong, label, maxLength));
        }

        return text;
    }

    private static List<ClassEntry> NormalizeClasses(IEnumerable<ClassEntry> classes)
    {
        ArgumentNullException.ThrowIfNull(classes);

        var result = new List<ClassEntry>();
        foreach (var entry in classes)
        {
            var classIndex = RequireIndex(entry.ClassIndex, Strings.SheetLabelClass);
            var subclass = entry.SubclassIndex is null ? null : NormalizeOptional(entry.SubclassIndex, IndexMaxLength, Strings.SheetLabelSubclass);
            if (entry.Level is < AbilityRules.MinLevel or > AbilityRules.MaxLevel)
            {
                throw DomainException.RuleViolation(string.Format(Strings.SheetClassLevelRange, AbilityRules.MinLevel, AbilityRules.MaxLevel));
            }

            if (result.Any(c => c.ClassIndex == classIndex))
            {
                throw DomainException.RuleViolation(string.Format(Strings.SheetClassDuplicated, classIndex));
            }

            result.Add(new ClassEntry(classIndex, subclass, entry.Level));
        }

        if (result.Sum(c => c.Level) > AbilityRules.MaxLevel)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetTotalLevelExceeded, AbilityRules.MaxLevel));
        }

        return result;
    }

    private static List<ProficiencyEntry> NormalizeProficiencies(IEnumerable<ProficiencyEntry> proficiencies)
    {
        ArgumentNullException.ThrowIfNull(proficiencies);

        var result = new List<ProficiencyEntry>();
        foreach (var entry in proficiencies)
        {
            if (!Enum.IsDefined(entry.Type) || !Enum.IsDefined(entry.Source))
            {
                throw DomainException.RuleViolation(Strings.SheetProficiencyTypeInvalid);
            }

            var key = RequireIndex(entry.Key, Strings.SheetLabelProficiency);
            if (entry.Expertise && entry.Type is not (ProficiencyType.Skill or ProficiencyType.Tool))
            {
                throw DomainException.RuleViolation(Strings.SheetExpertiseOnlySkillsAndTools);
            }

            if (result.Any(p => p.Type == entry.Type && p.Key == key))
            {
                throw DomainException.RuleViolation(string.Format(Strings.SheetProficiencyDuplicated, key));
            }

            result.Add(entry with { Key = key });
        }

        return result;
    }

    private static List<SpellEntry> NormalizeSpells(IEnumerable<SpellEntry> spells)
    {
        ArgumentNullException.ThrowIfNull(spells);

        var result = new List<SpellEntry>();
        foreach (var entry in spells)
        {
            var spellIndex = RequireIndex(entry.SpellIndex, Strings.SheetLabelSpell);
            var classIndex = RequireIndex(entry.ClassIndex, Strings.SheetLabelClass);
            if (result.Any(s => s.SpellIndex == spellIndex && s.ClassIndex == classIndex))
            {
                throw DomainException.RuleViolation(string.Format(Strings.SheetSpellDuplicated, spellIndex));
            }

            result.Add(new SpellEntry(spellIndex, classIndex, entry.IsPrepared || entry.AlwaysPrepared, entry.AlwaysPrepared));
        }

        return result;
    }

    private static List<OverrideEntry> NormalizeOverrides(IEnumerable<OverrideEntry> overrides)
    {
        ArgumentNullException.ThrowIfNull(overrides);

        var result = new List<OverrideEntry>();
        foreach (var entry in overrides)
        {
            var field = (entry.Field ?? string.Empty).Trim();
            OverrideFields.Validate(field, entry.Value);
            var note = entry.Note is null ? null : NormalizeOptional(entry.Note, CharacterOverride.NoteMaxLength, Strings.SheetLabelNote);
            if (result.Any(o => o.Field == field))
            {
                throw DomainException.RuleViolation(string.Format(Strings.SheetFieldOverriddenTwice, field));
            }

            result.Add(new OverrideEntry(field, entry.Value, note));
        }

        return result;
    }

    private static List<CharacterCondition> NormalizeConditions(IEnumerable<CharacterCondition> conditions)
    {
        var result = new List<CharacterCondition>();
        foreach (var condition in conditions)
        {
            var index = RequireIndex(condition.Index, Strings.SheetLabelCondition);
            var note = condition.Note is null ? null : NormalizeOptional(condition.Note, ConditionNoteMaxLength, Strings.SheetLabelNote);
            if (result.Any(c => c.Index == index))
            {
                throw DomainException.RuleViolation(string.Format(Strings.SheetConditionDuplicated, index));
            }

            result.Add(new CharacterCondition(index, note));
        }

        if (result.Count > MaxConditions)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetTooManyConditions, MaxConditions));
        }

        return result;
    }
}
