using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using FluentValidation;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Core.Application.Items;

public sealed record CreateShopRequest(string Name, string? Description = null, int? BuybackPercent = null);

public sealed class CreateShopRequestValidator : AbstractValidator<CreateShopRequest>
{
    public CreateShopRequestValidator()
    {
        RuleFor(x => x.Name)
            .Must(n => !string.IsNullOrWhiteSpace(n)).WithMessage(_ => Strings.ItemShopNameRequired)
            .Must(n => n is null || n.Trim().Length <= Shop.NameMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterNameTooLong, Shop.NameMaxLength));
        RuleFor(x => x.Description).MaximumLength(Shop.DescriptionMaxLength)
            .WithMessage(_ => string.Format(Strings.ItemShopDescriptionTooLong, Shop.DescriptionMaxLength));
        RuleFor(x => x.BuybackPercent).InclusiveBetween(0, 100).WithMessage(_ => Strings.ItemBuybackPercentOutOfRange);
    }
}

public sealed record UpdateShopRequest(string? Name = null, string? Description = null, bool? IsOpen = null, int? BuybackPercent = null);

public sealed class UpdateShopRequestValidator : AbstractValidator<UpdateShopRequest>
{
    public UpdateShopRequestValidator()
    {
        RuleFor(x => x.Name)
            .Must(n => !string.IsNullOrWhiteSpace(n)).WithMessage(_ => Strings.CharacterNameEmpty)
            .Must(n => n!.Trim().Length <= Shop.NameMaxLength).WithMessage(_ => string.Format(Strings.CharacterNameTooLong, Shop.NameMaxLength))
            .When(x => x.Name is not null);
        RuleFor(x => x.Description).MaximumLength(Shop.DescriptionMaxLength)
            .WithMessage(_ => string.Format(Strings.ItemShopDescriptionTooLong, Shop.DescriptionMaxLength));
        RuleFor(x => x.BuybackPercent).InclusiveBetween(0, 100).WithMessage(_ => Strings.ItemBuybackPercentOutOfRange);
    }
}

public sealed record AddShopItemRequest(Guid? TemplateId, ItemOverridesDto? Overrides, int Price, int? Stock = null);

public sealed class AddShopItemRequestValidator : AbstractValidator<AddShopItemRequest>
{
    public AddShopItemRequestValidator(IGameSystemRegistry systems)
    {
        RuleFor(x => x.Overrides)
            .Must((request, overrides) => request.TemplateId is not null || !string.IsNullOrWhiteSpace(overrides?.Name))
            .WithMessage(_ => Strings.ItemTemplateOrNameRequired);
        RuleFor(x => x.Overrides!).SetValidator(new ItemOverridesDtoValidator(systems)).When(x => x.Overrides is not null);
        RuleFor(x => x.Price).InclusiveBetween(0, ItemLimits.MaxCost).WithMessage(_ => MoneyLimits.PriceRangeMessage(systems.Default.Currency));
        RuleFor(x => x.Stock).InclusiveBetween(0, ItemLimits.MaxStock).WithMessage(_ => string.Format(Strings.ItemStockOutOfRange, ItemLimits.MaxStock));
    }
}

public sealed record BulkShopItem(Guid TemplateId, int? Price = null, int? Stock = null);

public sealed record AddShopItemsBulkRequest(IReadOnlyList<BulkShopItem> Items)
{
    public const int MaxItems = 200;
}

public sealed class AddShopItemsBulkRequestValidator : AbstractValidator<AddShopItemsBulkRequest>
{
    public AddShopItemsBulkRequestValidator(IGameSystemRegistry systems)
    {
        ArgumentNullException.ThrowIfNull(systems);
        RuleFor(x => x.Items)
            .NotNull().WithMessage(_ => Strings.ItemShopItemsRequired)
            .Must(items => items is { Count: > 0 and <= AddShopItemsBulkRequest.MaxItems })
            .WithMessage(_ => string.Format(Strings.ItemShopItemsBulkCount, AddShopItemsBulkRequest.MaxItems));
        RuleForEach(x => x.Items).ChildRules(item =>
        {
            item.RuleFor(i => i.TemplateId).NotEmpty().WithMessage(_ => Strings.ItemShopTemplateRequired);
            item.RuleFor(i => i.Price).InclusiveBetween(0, ItemLimits.MaxCost).WithMessage(_ => MoneyLimits.PriceRangeMessage(systems.Default.Currency));
            item.RuleFor(i => i.Stock).InclusiveBetween(0, ItemLimits.MaxStock).WithMessage(_ => string.Format(Strings.ItemStockOutOfRange, ItemLimits.MaxStock));
        }).When(x => x.Items is not null);
    }
}

public sealed record UpdateShopItemRequest
{
    public int? Price { get; init; }

    public Optional<int?> Stock { get; init; }

    public ItemOverridesDto? Overrides { get; init; }

    public int? SortOrder { get; init; }
}

public sealed class UpdateShopItemRequestValidator : AbstractValidator<UpdateShopItemRequest>
{
    public UpdateShopItemRequestValidator(IGameSystemRegistry systems)
    {
        RuleFor(x => x.Price).InclusiveBetween(0, ItemLimits.MaxCost).WithMessage(_ => MoneyLimits.PriceRangeMessage(systems.Default.Currency));
        RuleFor(x => x.Stock)
            .Must(s => !s.IsSet || s.Value is null || s.Value is >= 0 and <= ItemLimits.MaxStock)
            .WithMessage(_ => string.Format(Strings.ItemStockOutOfRange, ItemLimits.MaxStock));
        RuleFor(x => x.Overrides!).SetValidator(new ItemOverridesDtoValidator(systems)).When(x => x.Overrides is not null);
        RuleFor(x => x.SortOrder).InclusiveBetween(0, UpdateInventoryItemRequestValidator.MaxSortOrder)
            .WithMessage(_ => string.Format(Strings.ItemSortOrderOutOfRange, UpdateInventoryItemRequestValidator.MaxSortOrder));
    }
}
