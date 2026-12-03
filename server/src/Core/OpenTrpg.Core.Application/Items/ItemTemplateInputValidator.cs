using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using FluentValidation;

namespace OpenTrpg.Core.Application.Items;

public sealed class ItemTemplateInputValidator : AbstractValidator<ItemTemplateInput>
{
    public ItemTemplateInputValidator(IGameSystemRegistry systems)
    {
        ArgumentNullException.ThrowIfNull(systems);
        RuleFor(x => x.Name)
            .Must(n => !string.IsNullOrWhiteSpace(n)).WithMessage(_ => Strings.ItemNameRequired)
            .Must(n => n is null || n.Trim().Length <= ItemLimits.NameMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterNameTooLong, ItemLimits.NameMaxLength));
        RuleFor(x => x.Category).Must(c => ItemRules.IsCategory(systems.Default.Items, c)).WithMessage(_ => ItemRules.CategoryMessage(systems.Default.Items));
        RuleFor(x => x.Subcategory).Must(s => s is null || s.Trim().Length <= ItemLimits.SubcategoryMaxLength)
            .WithMessage(_ => string.Format(Strings.ItemSubcategoryMaxLength, ItemLimits.SubcategoryMaxLength));
        RuleFor(x => x.Cost).InclusiveBetween(0, ItemLimits.MaxCost)
            .WithMessage(_ => MoneyLimits.PriceRangeMessage(systems.Default.Currency));
        RuleFor(x => x.Weight).InclusiveBetween(0m, ItemLimits.MaxWeight)
            .WithMessage(_ => ItemRules.WeightMessage(systems.Default.Items));
        RuleFor(x => x.Description).Must(d => ItemRules.IsValidList(d, ItemLimits.DescriptionEntryMaxLength))
            .WithMessage(_ => ItemRules.ListMessage(Strings.ItemDescriptionListTooLong, ItemLimits.DescriptionEntryMaxLength));
        RuleFor(x => x)
            .Custom((input, context) => systems.Default.Items.ValidateTemplate(input.System, new ValidationContextSink<ItemTemplateInput>(context)))
            .When(x => x.System is not null);
    }
}
