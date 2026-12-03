using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using FluentValidation;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Application.Items;

public sealed record AddStashItemRequest
{
    public Guid? TemplateId { get; init; }

    public ItemOverridesDto? Overrides { get; init; }

    public int Quantity { get; init; } = 1;

    public string? Notes { get; init; }
}

public sealed class AddStashItemRequestValidator : AbstractValidator<AddStashItemRequest>
{
    public AddStashItemRequestValidator(IGameSystemRegistry systems)
    {
        RuleFor(x => x.Quantity).InclusiveBetween(1, ItemLimits.MaxQuantity)
            .WithMessage(_ => string.Format(Strings.ItemQuantityOutOfRange, ItemLimits.MaxQuantity));
        RuleFor(x => x.Overrides)
            .Must((request, overrides) => request.TemplateId is not null || !string.IsNullOrWhiteSpace(overrides?.Name))
            .WithMessage(_ => Strings.ItemTemplateOrNameRequired);
        RuleFor(x => x.Overrides!).SetValidator(new ItemOverridesDtoValidator(systems)).When(x => x.Overrides is not null);
        RuleFor(x => x.Notes).MaximumLength(ItemLimits.NotesMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterNotesTooLong, ItemLimits.NotesMaxLength));
    }
}

public sealed record UpdateStashItemRequest
{
    public int? Quantity { get; init; }

    public Optional<string?> Notes { get; init; }
}

public sealed class UpdateStashItemRequestValidator : AbstractValidator<UpdateStashItemRequest>
{
    public UpdateStashItemRequestValidator()
    {
        RuleFor(x => x.Quantity).InclusiveBetween(1, ItemLimits.MaxQuantity)
            .WithMessage(_ => string.Format(Strings.ItemQuantityOutOfRange, ItemLimits.MaxQuantity));
        RuleFor(x => x.Notes)
            .Must(n => !n.IsSet || n.Value is null || n.Value.Trim().Length <= ItemLimits.NotesMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterNotesTooLong, ItemLimits.NotesMaxLength));
    }
}

public sealed record TakeStashItemRequest(Guid CharacterId, int Quantity = 1);

public sealed class TakeStashItemRequestValidator : AbstractValidator<TakeStashItemRequest>
{
    public TakeStashItemRequestValidator()
    {
        RuleFor(x => x.CharacterId).NotEmpty().WithMessage(_ => Strings.ItemCharacterRequired);
        RuleFor(x => x.Quantity).InclusiveBetween(1, ItemLimits.MaxQuantity)
            .WithMessage(_ => string.Format(Strings.ItemQuantityOutOfRange, ItemLimits.MaxQuantity));
    }
}

public sealed record ReturnStashItemRequest(Guid CharacterId, Guid CharacterItemId, int Quantity = 1);

public sealed class ReturnStashItemRequestValidator : AbstractValidator<ReturnStashItemRequest>
{
    public ReturnStashItemRequestValidator()
    {
        RuleFor(x => x.CharacterId).NotEmpty().WithMessage(_ => Strings.ItemCharacterRequired);
        RuleFor(x => x.CharacterItemId).NotEmpty().WithMessage(_ => Strings.ItemReturnItemRequired);
        RuleFor(x => x.Quantity).InclusiveBetween(1, ItemLimits.MaxQuantity)
            .WithMessage(_ => string.Format(Strings.ItemQuantityOutOfRange, ItemLimits.MaxQuantity));
    }
}

public sealed record StashMoneyRequest(int Delta);

public sealed class StashMoneyRequestValidator : AbstractValidator<StashMoneyRequest>
{
    public StashMoneyRequestValidator(IGameSystemRegistry systems)
    {
        ArgumentNullException.ThrowIfNull(systems);
        RuleFor(x => x.Delta)
            .NotEqual(0).WithMessage(_ => MoneyLimits.AmountNonZeroMessage(systems.Default.Currency))
            .InclusiveBetween(-Character.MaxMoney, Character.MaxMoney)
            .WithMessage(_ => MoneyLimits.DeltaRangeMessage(systems.Default.Currency));
    }
}

public sealed record SplitStashMoneyRequest(IReadOnlyList<Guid>? CharacterIds = null);

public sealed class SplitStashMoneyRequestValidator : AbstractValidator<SplitStashMoneyRequest>
{
    public SplitStashMoneyRequestValidator()
    {
        RuleFor(x => x.CharacterIds!)
            .Must(ids => ids.Count <= PartyLoader.MaxCharacters)
            .WithMessage(_ => string.Format(Strings.ItemTooManyCharacters, PartyLoader.MaxCharacters))
            .Must(ids => ids.All(id => id != Guid.Empty)).WithMessage(_ => Strings.ItemCharactersInvalid)
            .When(x => x.CharacterIds is not null)
            .OverridePropertyName("characterIds");
    }
}

public sealed record PartyStashItemDto(
    Guid Id,
    Guid? TemplateId,
    EffectiveItemDto Item,
    int Quantity,
    int? Charges,
    int? ChargesMax,
    string? Notes,
    DateTimeOffset AddedAt,
    string? AddedByDisplayName);

public sealed record PartyStashDto(long Money, bool PlayersCanTakeFromStash, IReadOnlyList<PartyStashItemDto> Items);
