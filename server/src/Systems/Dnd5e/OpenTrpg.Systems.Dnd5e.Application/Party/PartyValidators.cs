using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Party;

public sealed record PartyRestRequest(string Kind, IReadOnlyList<Guid>? CharacterIds);

public static class PartyRestKinds
{
    public const string Short = "short";
    public const string Long = "long";
}

public sealed class PartyRestRequestValidator : AbstractValidator<PartyRestRequest>
{
    public const int MaxCharacters = PartyLoader.MaxCharacters;

    public PartyRestRequestValidator()
    {
        RuleFor(x => x.Kind)
            .Must(k => k is PartyRestKinds.Short or PartyRestKinds.Long)
            .WithMessage(_ => Strings.PartyRestKindInvalid);
        RuleFor(x => x.CharacterIds!)
            .Must(ids => ids.Count <= MaxCharacters).WithMessage(_ => string.Format(Strings.PartyCharacterCount, MaxCharacters))
            .Must(ids => ids.All(id => id != Guid.Empty)).WithMessage(_ => Strings.PartyCharactersInvalid)
            .When(x => x.CharacterIds is not null)
            .OverridePropertyName("characterIds");
    }
}

public sealed record PartyLevelRequest(IReadOnlyList<Guid>? CharacterIds);

public sealed class PartyLevelRequestValidator : AbstractValidator<PartyLevelRequest>
{
    public PartyLevelRequestValidator()
    {
        RuleFor(x => x.CharacterIds!)
            .Must(ids => ids.Count <= PartyRestRequestValidator.MaxCharacters)
            .WithMessage(_ => string.Format(Strings.PartyCharacterCount, PartyRestRequestValidator.MaxCharacters))
            .Must(ids => ids.All(id => id != Guid.Empty)).WithMessage(_ => Strings.PartyCharactersInvalid)
            .When(x => x.CharacterIds is not null)
            .OverridePropertyName("characterIds");
    }
}

public sealed record PartyAdjustment(
    Guid CharacterId,
    int? HitPointsDelta = null,
    int? TemporaryHitPoints = null,
    IReadOnlyList<ConditionRequest>? AddConditions = null,
    IReadOnlyList<string>? RemoveConditions = null,
    int? HitPointsMax = null);

public sealed class PartyAdjustmentValidator : AbstractValidator<PartyAdjustment>
{
    public const int MaxHitPointsDelta = 999;

    public PartyAdjustmentValidator()
    {
        RuleFor(x => x.CharacterId).NotEmpty().WithMessage(_ => Strings.PartyCharacterRequired);
        RuleFor(x => x.HitPointsDelta).InclusiveBetween(-MaxHitPointsDelta, MaxHitPointsDelta)
            .WithMessage(_ => string.Format(Strings.EncounterDeltaRange, MaxHitPointsDelta));
        RuleFor(x => x.TemporaryHitPoints).InclusiveBetween(0, Dnd5eCharacter.MaxTemporaryHitPoints)
            .WithMessage(_ => string.Format(Strings.EncounterTemporaryHitPointsRange, Dnd5eCharacter.MaxTemporaryHitPoints));
        RuleFor(x => x.HitPointsMax).InclusiveBetween(0, OverrideFields.MaxValue)
            .WithMessage(_ => string.Format(Strings.PartyMaxHitPointsRange, OverrideFields.MaxValue));
        RuleFor(x => x.AddConditions!)
            .Must(c => c.Count <= Dnd5eCharacter.MaxConditions)
            .WithMessage(_ => string.Format(Strings.PartyConditionCount, Dnd5eCharacter.MaxConditions))
            .When(x => x.AddConditions is not null)
            .OverridePropertyName("addConditions");
        RuleForEach(x => x.AddConditions)
            .NotNull().WithMessage(_ => Strings.PartyConditionNull)
            .ChildRules(c =>
            {
                c.RuleFor(e => e.Index)
                    .Must(i => !string.IsNullOrWhiteSpace(i)).WithMessage(_ => Strings.PartyConditionRequired)
                    .MaximumLength(Dnd5eCharacter.IndexMaxLength).WithMessage(_ => string.Format(Strings.PartyConditionLength, Dnd5eCharacter.IndexMaxLength));
                c.RuleFor(e => e.Note).MaximumLength(Dnd5eCharacter.ConditionNoteMaxLength)
                    .WithMessage(_ => string.Format(Strings.PartyNoteLength, Dnd5eCharacter.ConditionNoteMaxLength));
            });
        RuleFor(x => x.RemoveConditions!)
            .Must(c => c.Count <= Dnd5eCharacter.MaxConditions)
            .WithMessage(_ => string.Format(Strings.PartyRemoveConditionCount, Dnd5eCharacter.MaxConditions))
            .Must(c => c.All(i => !string.IsNullOrWhiteSpace(i)))
            .WithMessage(_ => Strings.PartyRemoveConditionRequired)
            .When(x => x.RemoveConditions is not null)
            .OverridePropertyName("removeConditions");
    }
}

public sealed class PartyAdjustmentsValidator : AbstractValidator<List<PartyAdjustment>>
{
    public const int MaxAdjustments = 100;

    public PartyAdjustmentsValidator()
    {
        RuleFor(x => x)
            .Must(a => a.Count is > 0 and <= MaxAdjustments)
            .WithMessage(_ => string.Format(Strings.PartyAdjustmentCount, MaxAdjustments))
            .Must(a => a.Where(e => e is not null).Select(e => e.CharacterId).Distinct().Count() == a.Count(e => e is not null))
            .WithMessage(_ => Strings.PartyAdjustmentDuplicate)
            .OverridePropertyName("adjustments");
        RuleForEach(x => x)
            .NotNull().WithMessage(_ => Strings.PartyAdjustmentNull)
            .SetValidator(new PartyAdjustmentValidator())
            .OverridePropertyName("adjustments");
    }
}
