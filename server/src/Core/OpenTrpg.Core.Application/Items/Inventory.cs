using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using FluentValidation;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Application.Items;

public sealed record AddInventoryItemRequest
{
    public Guid? TemplateId { get; init; }

    public int Quantity { get; init; } = 1;

    public ItemOverridesDto? Overrides { get; init; }
}

public sealed class AddInventoryItemRequestValidator : AbstractValidator<AddInventoryItemRequest>
{
    public AddInventoryItemRequestValidator(IGameSystemRegistry systems)
    {
        RuleFor(x => x.Quantity).InclusiveBetween(1, ItemLimits.MaxQuantity)
            .WithMessage(_ => string.Format(Strings.ItemQuantityOutOfRange, ItemLimits.MaxQuantity));
        RuleFor(x => x.Overrides)
            .Must((request, overrides) => request.TemplateId is not null || !string.IsNullOrWhiteSpace(overrides?.Name))
            .WithMessage(_ => Strings.ItemTemplateOrNameRequired);
        RuleFor(x => x.Overrides!).SetValidator(new ItemOverridesDtoValidator(systems)).When(x => x.Overrides is not null);
    }
}

public sealed record UpdateInventoryItemRequest
{
    public bool? Equipped { get; init; }

    public Optional<string?> Notes { get; init; }

    public int? SortOrder { get; init; }

    public Optional<int?> Charges { get; init; }

    public JsonObject? System { get; init; }
}

public sealed class UpdateInventoryItemRequestValidator : AbstractValidator<UpdateInventoryItemRequest>
{
    public const int MaxSortOrder = 100_000;

    public UpdateInventoryItemRequestValidator(IGameSystemRegistry systems)
    {
        ArgumentNullException.ThrowIfNull(systems);
        RuleFor(x => x.Notes)
            .Must(n => !n.IsSet || n.Value is null || n.Value.Trim().Length <= ItemLimits.NotesMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterNotesTooLong, ItemLimits.NotesMaxLength));
        RuleFor(x => x.SortOrder).InclusiveBetween(0, MaxSortOrder).WithMessage(_ => string.Format(Strings.ItemSortOrderOutOfRange, MaxSortOrder));
        RuleFor(x => x.Charges)
            .Must(c => !c.IsSet || c.Value is null || c.Value is >= 0 and <= ItemLimits.MaxCharges)
            .WithMessage(_ => string.Format(Strings.ItemChargesOutOfRange, ItemLimits.MaxCharges));
        RuleFor(x => x)
            .Custom((request, context) => systems.Default.Items.ValidateEntrySystem(request.System!, new ValidationContextSink<UpdateInventoryItemRequest>(context)))
            .When(x => x.System is not null);
    }
}

public sealed record RemoveInventoryItemRequest(int? Quantity = null);

public sealed class RemoveInventoryItemRequestValidator : AbstractValidator<RemoveInventoryItemRequest>
{
    public RemoveInventoryItemRequestValidator()
    {
        RuleFor(x => x.Quantity).InclusiveBetween(1, ItemLimits.MaxQuantity)
            .WithMessage(_ => string.Format(Strings.ItemQuantityOutOfRange, ItemLimits.MaxQuantity));
    }
}

public sealed record RemoveItemPayload(Guid ItemId, int? Quantity, string ItemName);

public sealed record AdjustMoneyRequest(int Delta, string? Reason = null);

public sealed class AdjustMoneyRequestValidator : AbstractValidator<AdjustMoneyRequest>
{
    public const int ReasonMaxLength = 500;

    public AdjustMoneyRequestValidator(IGameSystemRegistry systems)
    {
        ArgumentNullException.ThrowIfNull(systems);
        RuleFor(x => x.Delta)
            .NotEqual(0).WithMessage(_ => Strings.ItemMoneyAmountNonZero)
            .InclusiveBetween(-Character.MaxMoney, Character.MaxMoney)
            .WithMessage(_ => MoneyLimits.DeltaRangeMessage(systems.Default.Currency));
        RuleFor(x => x.Reason).MaximumLength(ReasonMaxLength)
            .WithMessage(_ => string.Format(Strings.ItemMoneyReasonTooLong, ReasonMaxLength));
    }
}
