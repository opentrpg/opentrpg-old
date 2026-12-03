using FluentValidation;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record CreateEntityRequest(string Key, string? Name = null);

public sealed record EnterFormRequest(string? FormIndex = null, string? Name = null);

public sealed record UnseatRequest(Guid CharacterId);

public sealed record EntityDamageRequest(int Amount);

public sealed record EntityHitPointsRequest(string Kind, int? Delta = null, int? Current = null, int? Temporary = null, IReadOnlyList<string>? Affects = null);

public static class EntityHitPointsKinds
{
    public const string Heal = "heal";
    public const string Repair = "repair";
    public const string Set = "set";

    public static IReadOnlyList<string> All { get; } = [Heal, Repair, Set];
}

public sealed class CreateEntityRequestValidator : AbstractValidator<CreateEntityRequest>
{
    public CreateEntityRequestValidator()
    {
        RuleFor(x => x.Key).NotEmpty().WithMessage(_ => Strings.CharEntityKeyRequired)
            .MaximumLength(CharacterEntity.KeyMaxLength).WithMessage(_ => Strings.CharEntityKeyRequired);
        RuleFor(x => x.Name).MaximumLength(CharacterEntity.NameMaxLength)
            .WithMessage(_ => string.Format(Strings.CharEntityNameTooLong, CharacterEntity.NameMaxLength));
    }
}

public sealed class EnterFormRequestValidator : AbstractValidator<EnterFormRequest>
{
    public EnterFormRequestValidator()
    {
        RuleFor(x => x.FormIndex).MaximumLength(Dnd5eCharacter.IndexMaxLength).WithMessage(_ => Strings.CharEntityFormUnknown);
        RuleFor(x => x.Name).MaximumLength(CharacterEntity.NameMaxLength)
            .WithMessage(_ => string.Format(Strings.CharEntityNameTooLong, CharacterEntity.NameMaxLength));
    }
}

public sealed class EntityDamageRequestValidator : AbstractValidator<EntityDamageRequest>
{
    public EntityDamageRequestValidator()
    {
        RuleFor(x => x.Amount).InclusiveBetween(1, DamageRequestValidator.MaxDamage)
            .WithMessage(_ => string.Format(Strings.CharTrackDamageRange, DamageRequestValidator.MaxDamage));
    }
}

public sealed class EntityHitPointsRequestValidator : AbstractValidator<EntityHitPointsRequest>
{
    public EntityHitPointsRequestValidator()
    {
        RuleFor(x => x.Kind).Must(k => EntityHitPointsKinds.All.Contains(k))
            .WithMessage(_ => string.Format(Strings.CharEntityHitPointsKindInvalid, string.Join(", ", EntityHitPointsKinds.All)));
        RuleFor(x => x.Delta).NotNull().InclusiveBetween(1, CharacterEntity.MaxHitPoints)
            .When(x => x.Kind is EntityHitPointsKinds.Heal or EntityHitPointsKinds.Repair)
            .WithMessage(_ => string.Format(Strings.CharEntityDeltaRange, CharacterEntity.MaxHitPoints));
        RuleFor(x => x).Must(x => x.Current is not null || x.Temporary is not null)
            .When(x => x.Kind == EntityHitPointsKinds.Set)
            .WithMessage(_ => Strings.CharEntitySetRequired)
            .OverridePropertyName("current");
        RuleFor(x => x.Current).InclusiveBetween(0, CharacterEntity.MaxHitPoints)
            .WithMessage(_ => string.Format(Strings.CharEntityDeltaRange, CharacterEntity.MaxHitPoints));
        RuleFor(x => x.Temporary).InclusiveBetween(0, Dnd5eCharacter.MaxTemporaryHitPoints)
            .WithMessage(_ => string.Format(Strings.CharTrackTempHitPointsRange, Dnd5eCharacter.MaxTemporaryHitPoints));
    }
}
