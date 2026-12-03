using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record ConditionRequest(string Index, string? Note = null);

public sealed record CombatUpdateRequest(
    int? HitPointsCurrent,
    int? TemporaryHitPoints,
    int? DeathSaveSuccesses,
    int? DeathSaveFailures,
    int? ExhaustionLevel,
    IReadOnlyList<ConditionRequest>? Conditions,
    bool? Inspiration,
    string? ConcentratingOnSpellIndex = null,
    int? InspirationPoints = null);

public sealed class CombatUpdateRequestValidator : AbstractValidator<CombatUpdateRequest>
{
    public CombatUpdateRequestValidator()
    {
        RuleFor(x => x.HitPointsCurrent).GreaterThanOrEqualTo(0).WithMessage(_ => Strings.CharTrackHitPointsNegative);
        RuleFor(x => x.TemporaryHitPoints).InclusiveBetween(0, Dnd5eCharacter.MaxTemporaryHitPoints)
            .WithMessage(_ => string.Format(Strings.CharTrackTempHitPointsRange, Dnd5eCharacter.MaxTemporaryHitPoints));
        RuleFor(x => x.DeathSaveSuccesses).InclusiveBetween(0, Dnd5eCharacter.MaxDeathSaves)
            .WithMessage(_ => string.Format(Strings.CharTrackDeathSavesRange, Dnd5eCharacter.MaxDeathSaves));
        RuleFor(x => x.DeathSaveFailures).InclusiveBetween(0, Dnd5eCharacter.MaxDeathSaveFailures)
            .WithMessage(_ => string.Format(Strings.CharTrackDeathSaveFailuresRange, Dnd5eCharacter.MaxDeathSaveFailures));
        RuleFor(x => x.InspirationPoints).InclusiveBetween(0, Dnd5eCharacter.MaxPoints)
            .WithMessage(_ => string.Format(Strings.CharTrackInspirationRange, Dnd5eCharacter.MaxPoints));
        RuleFor(x => x.ExhaustionLevel).InclusiveBetween(0, Dnd5eCharacter.MaxExhaustionLevel)
            .WithMessage(_ => string.Format(Strings.CharTrackExhaustionRange, Dnd5eCharacter.MaxExhaustionLevel));
        RuleFor(x => x.ConcentratingOnSpellIndex).MaximumLength(Dnd5eCharacter.IndexMaxLength)
            .WithMessage(_ => string.Format(Strings.CharTrackSpellIndexTooLong, Dnd5eCharacter.IndexMaxLength));
        RuleFor(x => x.Conditions!)
            .Must(c => c.Count <= Dnd5eCharacter.MaxConditions)
            .WithMessage(_ => string.Format(Strings.CharTrackConditionsTooMany, Dnd5eCharacter.MaxConditions))
            .When(x => x.Conditions is not null)
            .OverridePropertyName("conditions");
        RuleForEach(x => x.Conditions)
            .NotNull().WithMessage(_ => Strings.CharTrackConditionNull)
            .ChildRules(c =>
            {
                c.RuleFor(e => e.Index).NotEmpty().WithMessage(_ => Strings.CharTrackConditionRequired)
                    .MaximumLength(Dnd5eCharacter.IndexMaxLength).WithMessage(_ => string.Format(Strings.CharTrackConditionTooLong, Dnd5eCharacter.IndexMaxLength));
                c.RuleFor(e => e.Note).MaximumLength(Dnd5eCharacter.ConditionNoteMaxLength)
                    .WithMessage(_ => string.Format(Strings.CharTrackNoteTooLong, Dnd5eCharacter.ConditionNoteMaxLength));
            });
    }
}

public sealed record ConcentrationRequest(string? SpellIndex);

public sealed class ConcentrationRequestValidator : AbstractValidator<ConcentrationRequest>
{
    public ConcentrationRequestValidator()
    {
        RuleFor(x => x.SpellIndex).MaximumLength(Dnd5eCharacter.IndexMaxLength)
            .WithMessage(_ => string.Format(Strings.CharTrackSpellIndexTooLong, Dnd5eCharacter.IndexMaxLength));
    }
}

public sealed record DamageRequest(int Amount);

public sealed class DamageRequestValidator : AbstractValidator<DamageRequest>
{
    public const int MaxDamage = 999;

    public DamageRequestValidator()
    {
        RuleFor(x => x.Amount).InclusiveBetween(1, MaxDamage).WithMessage(_ => string.Format(Strings.CharTrackDamageRange, MaxDamage));
    }
}

public sealed record DamageOutcomeDto(
    Guid CharacterId,
    int Damage,
    int HitPointsCurrent,
    string? ConcentratingOn,
    int? ConcentrationCheckDc,
    bool ConcentrationEnded)
{
    [System.Text.Json.Serialization.JsonIgnore(Condition = System.Text.Json.Serialization.JsonIgnoreCondition.WhenWritingNull)]
    public FormDamage? Form { get; init; }

    public static DamageOutcomeDto From(Guid characterId, DamageResult result) => new(
        characterId, result.Damage, result.HitPointsCurrent, result.ConcentratingOn, result.ConcentrationCheckDc, result.ConcentrationEnded)
    {
        Form = result.Form,
    };
}

public sealed record DamageResultDto(CharacterDetailDto Character, DamageOutcomeDto Outcome);

public sealed record ResourceRollsRequest(IReadOnlyList<int>? Values);

public sealed class ResourceRollsRequestValidator : AbstractValidator<ResourceRollsRequest>
{
    public ResourceRollsRequestValidator()
    {
        RuleFor(x => x.Values).NotEmpty().WithMessage(_ => Strings.CharTrackRollValuesRequired)
            .Must(v => v is null || v.Count <= RollOnRest.MaxCount).WithMessage(_ => string.Format(Strings.CharTrackRollsTooMany, RollOnRest.MaxCount));
    }
}

public sealed record RechargeRollRequest(int Value);

public sealed record RechargeRollResultDto(CharacterDetailDto Character, bool Recharged);

public sealed record AddResourceRequest(string Name, int Max, string Recharge);

public sealed class AddResourceRequestValidator : AbstractValidator<AddResourceRequest>
{
    public static IReadOnlyList<string> ManualRecharges { get; } = Enum.GetNames<RechargeKind>().Where(n => n != nameof(RechargeKind.Custom)).ToList();

    public AddResourceRequestValidator()
    {
        RuleFor(x => x.Name)
            .Must(n => !string.IsNullOrWhiteSpace(n)).WithMessage(_ => Strings.CharTrackResourceNameRequired)
            .Must(n => n is null || n.Trim().Length <= CharacterResource.NameMaxLength)
            .WithMessage(_ => string.Format(Strings.CharTrackResourceNameTooLong, CharacterResource.NameMaxLength));
        RuleFor(x => x.Max).InclusiveBetween(1, CharacterResource.MaxUses)
            .WithMessage(_ => string.Format(Strings.CharTrackResourceMaxRange, CharacterResource.MaxUses));
        RuleFor(x => x.Recharge).Must(r => EnumNames.TryParse(r, out RechargeKind kind) && kind != RechargeKind.Custom)
            .WithMessage(_ => string.Format(Strings.CharTrackRechargeInvalid, EnumNames.Describe(ManualRecharges)));
    }
}

public sealed record ShortRestRequest(IReadOnlyDictionary<string, int>? HitDice, Entities.EntityHitDice? EntityHitDice = null);

public sealed class ShortRestRequestValidator : AbstractValidator<ShortRestRequest>
{
    public ShortRestRequestValidator()
    {
        RuleFor(x => x.HitDice!)
            .Must(d => d.All(e => !string.IsNullOrWhiteSpace(e.Key) && e.Value is >= 0 and <= 20))
            .WithMessage(_ => Strings.CharTrackHitDiceRange)
            .When(x => x.HitDice is not null)
            .OverridePropertyName("hitDice");
        RuleFor(x => x.EntityHitDice!.Dice)
            .Must(d => d is not null && d.All(e => !string.IsNullOrWhiteSpace(e.Key) && e.Value is >= 0 and <= 20))
            .WithMessage(_ => Strings.CharTrackHitDiceRange)
            .When(x => x.EntityHitDice is not null)
            .OverridePropertyName("entityHitDice");
    }
}
