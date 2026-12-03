using FluentValidation;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Characters;

public record CharacterProfilePatch
{
    public string? Name { get; init; }

    public string? Notes { get; init; }

    public string? Backstory { get; init; }

    public int? Money { get; init; }
}

public sealed class CharacterProfilePatchValidator : AbstractValidator<CharacterProfilePatch>
{
    public CharacterProfilePatchValidator(IGameSystemRegistry systems)
    {
        ArgumentNullException.ThrowIfNull(systems);
        RuleFor(x => x.Name)
            .NotEmpty().WithMessage(_ => Strings.CharacterNameEmpty)
            .MaximumLength(Character.NameMaxLength).WithMessage(_ => string.Format(Strings.CharacterNameTooLong, Character.NameMaxLength))
            .When(x => x.Name is not null);
        RuleFor(x => x.Notes).MaximumLength(Character.TextMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterNotesTooLong, Character.TextMaxLength));
        RuleFor(x => x.Backstory).MaximumLength(Character.TextMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterBackstoryTooLong, Character.TextMaxLength));
        RuleFor(x => x.Money).InclusiveBetween(0, Character.MaxMoney)
            .WithMessage(_ => MoneyLimits.MoneyRangeMessage(systems.Default.Currency))
            .When(x => x.Money is not null);
    }
}
