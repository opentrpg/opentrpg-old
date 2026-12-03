using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Rules;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class SheetPatchValidator : AbstractValidator<SheetPatch>
{
    public const int MaxClasses = 20;
    public const int MaxProficiencies = 200;
    public const int MaxSpells = 500;
    public const int MaxOverrides = 100;

    public static string HeightMessage =>
        string.Format(Strings.CharPatchHeightOutOfRange, Dnd5eCharacter.MinHeightInches, Dnd5eCharacter.MaxHeightInches);

    public static string WeightMessage =>
        string.Format(Strings.CharPatchWeightOutOfRange, Dnd5eCharacter.MinWeightPounds, Dnd5eCharacter.MaxWeightPounds);

    private static string ScoreMessage =>
        string.Format(Strings.CharPatchScoreRange, AbilityRules.MinScore, AbilityRules.MaxScore);

    public SheetPatchValidator(IGameSystemRegistry systems)
    {
        Include(new CharacterProfilePatchValidator(systems));

        ClearableIndex(x => x.RaceIndex, "raceIndex", Dnd5eCharacter.IndexMaxLength, () => Strings.CharPatchLabelRace);
        ClearableIndex(x => x.SubraceIndex, "subraceIndex", Dnd5eCharacter.IndexMaxLength, () => Strings.CharPatchLabelSubrace);
        ClearableIndex(x => x.BackgroundIndex, "backgroundIndex", Dnd5eCharacter.IndexMaxLength, () => Strings.CharPatchLabelBackground);
        ClearableIndex(x => x.Alignment, "alignment", Dnd5eCharacter.AlignmentMaxLength, () => Strings.CharPatchLabelAlignment);

        RuleFor(x => x.HpMode)
            .Must(EnumNames.IsValid<HpMode>)
            .WithMessage(_ => string.Format(Strings.CharPatchHpModeInvalid, EnumNames.Describe<HpMode>()))
            .When(x => x.HpMode is not null);

        When(x => x.BaseAbilities is not null, () =>
        {
            RuleFor(x => x.BaseAbilities!.Str).InclusiveBetween(AbilityRules.MinScore, AbilityRules.MaxScore).WithMessage(_ => ScoreMessage).OverridePropertyName("baseAbilities.str");
            RuleFor(x => x.BaseAbilities!.Dex).InclusiveBetween(AbilityRules.MinScore, AbilityRules.MaxScore).WithMessage(_ => ScoreMessage).OverridePropertyName("baseAbilities.dex");
            RuleFor(x => x.BaseAbilities!.Con).InclusiveBetween(AbilityRules.MinScore, AbilityRules.MaxScore).WithMessage(_ => ScoreMessage).OverridePropertyName("baseAbilities.con");
            RuleFor(x => x.BaseAbilities!.Int).InclusiveBetween(AbilityRules.MinScore, AbilityRules.MaxScore).WithMessage(_ => ScoreMessage).OverridePropertyName("baseAbilities.int");
            RuleFor(x => x.BaseAbilities!.Wis).InclusiveBetween(AbilityRules.MinScore, AbilityRules.MaxScore).WithMessage(_ => ScoreMessage).OverridePropertyName("baseAbilities.wis");
            RuleFor(x => x.BaseAbilities!.Cha).InclusiveBetween(AbilityRules.MinScore, AbilityRules.MaxScore).WithMessage(_ => ScoreMessage).OverridePropertyName("baseAbilities.cha");
        });

        When(x => x.Classes is not null, () =>
        {
            RuleFor(x => x.Classes!)
                .Must(c => c.Count <= MaxClasses).WithMessage(_ => string.Format(Strings.CharPatchClassesTooMany, MaxClasses))
                .Must(c => c.Where(e => e is not null).Select(e => e.ClassIndex?.Trim()).Distinct().Count() == c.Count(e => e is not null))
                .WithMessage(_ => Strings.CharPatchClassDuplicate)
                .Must(c => c.Where(e => e is not null).Sum(e => Math.Max(0, e.Level)) <= AbilityRules.MaxLevel)
                .WithMessage(_ => string.Format(Strings.CharPatchTotalLevelMax, AbilityRules.MaxLevel))
                .OverridePropertyName("classes");
            RuleForEach(x => x.Classes!)
                .NotNull().WithMessage(_ => Strings.CharPatchClassNull)
                .ChildRules(c =>
                {
                    c.RuleFor(e => e.ClassIndex).NotEmpty().WithMessage(_ => Strings.CharPatchClassRequired)
                        .MaximumLength(Dnd5eCharacter.IndexMaxLength).WithMessage(_ => string.Format(Strings.CharPatchClassIndexTooLong, Dnd5eCharacter.IndexMaxLength));
                    c.RuleFor(e => e.SubclassIndex).MaximumLength(Dnd5eCharacter.IndexMaxLength)
                        .WithMessage(_ => string.Format(Strings.CharPatchSubclassIndexTooLong, Dnd5eCharacter.IndexMaxLength));
                    c.RuleFor(e => e.Level).InclusiveBetween(AbilityRules.MinLevel, AbilityRules.MaxLevel)
                        .WithMessage(_ => string.Format(Strings.CharPatchClassLevelRange, AbilityRules.MinLevel, AbilityRules.MaxLevel));
                })
                .OverridePropertyName("classes");
        });

        When(x => x.Proficiencies is not null, () =>
        {
            RuleFor(x => x.Proficiencies!)
                .Must(p => p.Count <= MaxProficiencies).WithMessage(_ => string.Format(Strings.CharPatchProficienciesTooMany, MaxProficiencies))
                .Must(p => p.Where(e => e is not null).Select(e => (e.Type, e.Key?.Trim())).Distinct().Count() == p.Count(e => e is not null))
                .WithMessage(_ => Strings.CharPatchProficiencyDuplicate)
                .OverridePropertyName("proficiencies");
            RuleForEach(x => x.Proficiencies!)
                .NotNull().WithMessage(_ => Strings.CharPatchProficiencyNull)
                .ChildRules(p =>
                {
                    p.RuleFor(e => e.Type).Must(EnumNames.IsValid<ProficiencyType>)
                        .WithMessage(_ => string.Format(Strings.CharPatchProficiencyTypeInvalid, EnumNames.Describe<ProficiencyType>()));
                    p.RuleFor(e => e.Key).NotEmpty().WithMessage(_ => Strings.CharPatchProficiencyRequired)
                        .MaximumLength(Dnd5eCharacter.IndexMaxLength).WithMessage(_ => string.Format(Strings.CharPatchProficiencyTooLong, Dnd5eCharacter.IndexMaxLength));
                    p.RuleFor(e => e.Source).Must(EnumNames.IsValid<ProficiencySource>)
                        .WithMessage(_ => string.Format(Strings.CharPatchProficiencySourceInvalid, EnumNames.Describe<ProficiencySource>()))
                        .When(e => e.Source is not null);
                    p.RuleFor(e => e.Expertise)
                        .Must((e, expertise) => !expertise || e.Type is nameof(ProficiencyType.Skill) or nameof(ProficiencyType.Tool))
                        .WithMessage(_ => Strings.CharPatchExpertiseOnlySkillsTools);
                })
                .OverridePropertyName("proficiencies");
        });

        When(x => x.Spells is not null, () =>
        {
            RuleFor(x => x.Spells!)
                .Must(s => s.Count <= MaxSpells).WithMessage(_ => string.Format(Strings.CharPatchSpellsTooMany, MaxSpells))
                .Must(s => s.Where(e => e is not null).Select(e => (e.SpellIndex?.Trim(), e.ClassIndex?.Trim())).Distinct().Count() == s.Count(e => e is not null))
                .WithMessage(_ => Strings.CharPatchSpellDuplicate)
                .OverridePropertyName("spells");
            RuleForEach(x => x.Spells!)
                .NotNull().WithMessage(_ => Strings.CharPatchSpellNull)
                .ChildRules(s =>
                {
                    s.RuleFor(e => e.SpellIndex).NotEmpty().WithMessage(_ => Strings.CharPatchSpellRequired)
                        .MaximumLength(Dnd5eCharacter.IndexMaxLength).WithMessage(_ => string.Format(Strings.CharPatchSpellIndexTooLong, Dnd5eCharacter.IndexMaxLength));
                    s.RuleFor(e => e.ClassIndex).NotEmpty().WithMessage(_ => Strings.CharPatchSpellClassRequired)
                        .MaximumLength(Dnd5eCharacter.IndexMaxLength).WithMessage(_ => string.Format(Strings.CharPatchClassIndexTooLong, Dnd5eCharacter.IndexMaxLength));
                })
                .OverridePropertyName("spells");
        });

        When(x => x.Overrides is not null, () =>
        {
            RuleFor(x => x.Overrides!)
                .Must(o => o.Count <= MaxOverrides).WithMessage(_ => string.Format(Strings.CharPatchOverridesTooMany, MaxOverrides))
                .Must(o => o.Where(e => e is not null).Select(e => e.Field?.Trim()).Distinct().Count() == o.Count(e => e is not null))
                .WithMessage(_ => Strings.CharPatchOverrideDuplicate)
                .OverridePropertyName("overrides");
            RuleForEach(x => x.Overrides!)
                .NotNull().WithMessage(_ => Strings.CharPatchOverrideNull)
                .ChildRules(o =>
                {
                    o.RuleFor(e => e.Field)
                        .Must(f => f is not null && OverrideFields.IsValid(f.Trim()))
                        .WithMessage(e => string.Format(Strings.CharPatchOverrideNotAllowed, e.Field));
                    o.RuleFor(e => e.Value)
                        .Must((e, value) => e.Field is null || IsOverrideValueInRange(e.Field.Trim(), value))
                        .WithMessage(e => OverrideRangeMessage(e.Field?.Trim() ?? string.Empty));
                    o.RuleFor(e => e.Note).MaximumLength(CharacterOverride.NoteMaxLength)
                        .WithMessage(_ => string.Format(Strings.CharPatchNoteTooLong, CharacterOverride.NoteMaxLength));
                })
                .OverridePropertyName("overrides");
        });

        RuleFor(x => x.PersonalityTraits).MaximumLength(Dnd5eCharacter.PersonalityMaxLength)
            .WithMessage(_ => string.Format(Strings.CharPatchTraitsTooLong, Dnd5eCharacter.PersonalityMaxLength));
        RuleFor(x => x.Ideals).MaximumLength(Dnd5eCharacter.PersonalityMaxLength)
            .WithMessage(_ => string.Format(Strings.CharPatchIdealsTooLong, Dnd5eCharacter.PersonalityMaxLength));
        RuleFor(x => x.Bonds).MaximumLength(Dnd5eCharacter.PersonalityMaxLength)
            .WithMessage(_ => string.Format(Strings.CharPatchBondsTooLong, Dnd5eCharacter.PersonalityMaxLength));
        RuleFor(x => x.Flaws).MaximumLength(Dnd5eCharacter.PersonalityMaxLength)
            .WithMessage(_ => string.Format(Strings.CharPatchFlawsTooLong, Dnd5eCharacter.PersonalityMaxLength));
        RuleFor(x => x.HeightInches)
            .Must(v => !v.IsSet || v.Value is null || v.Value is >= Dnd5eCharacter.MinHeightInches and <= Dnd5eCharacter.MaxHeightInches)
            .WithMessage(_ => HeightMessage)
            .OverridePropertyName("heightInches");
        RuleFor(x => x.WeightPounds)
            .Must(v => !v.IsSet || v.Value is null || v.Value is >= Dnd5eCharacter.MinWeightPounds and <= Dnd5eCharacter.MaxWeightPounds)
            .WithMessage(_ => WeightMessage)
            .OverridePropertyName("weightPounds");
        RuleFor(x => x.BackgroundDetail).MaximumLength(Dnd5eCharacter.BackgroundDetailMaxLength)
            .WithMessage(_ => string.Format(Strings.CharPatchBackgroundDetailTooLong, Dnd5eCharacter.BackgroundDetailMaxLength));
    }

    private static (int Min, int Max) OverrideRange(string field) => field switch
    {
        _ when field.StartsWith(OverrideFields.AbilityPrefix, StringComparison.Ordinal) => (AbilityRules.MinScore, AbilityRules.MaxScore),
        OverrideFields.HitPointsMax or OverrideFields.ArmorClass or OverrideFields.Speed
            or OverrideFields.PassivePerception or OverrideFields.SpellSaveDc => (0, OverrideFields.MaxValue),
        _ => (OverrideFields.MinValue, OverrideFields.MaxValue),
    };

    private static bool IsOverrideValueInRange(string field, int value)
    {
        var (min, max) = OverrideRange(field);
        return value >= min && value <= max;
    }

    private static string OverrideRangeMessage(string field)
    {
        var (min, max) = OverrideRange(field);
        return string.Format(Strings.CharPatchOverrideRange, field, min, max);
    }

    private void ClearableIndex(System.Linq.Expressions.Expression<Func<SheetPatch, Optional<string?>>> property, string name, int maxLength, Func<string> label)
    {
        RuleFor(property)
            .Must(v => !v.IsSet || v.Value is null || v.Value.Trim().Length <= maxLength)
            .WithMessage(_ => string.Format(Strings.CharPatchIndexTooLong, label(), maxLength))
            .OverridePropertyName(name);
    }
}
